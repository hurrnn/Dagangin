import 'dart:async';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/recap/controllers/recap_controller.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('combines summary, variants, and recent transactions', () async {
    final controller = RecapController(database);
    addTearDown(controller.dispose);

    await database.saveTransaction(
      items: const [
        CartItem(productId: 1, quantity: 2),
        CartItem(productId: 7, quantity: 1),
      ],
      paymentMethod: 'tunai',
      paidAmount: 20000,
    );

    final snapshot = await controller.stream.first.timeout(
      const Duration(seconds: 2),
    );

    expect(snapshot.summary.transactionCount, 1);
    expect(snapshot.summary.totalAmount, 11000);
    expect(snapshot.summary.piecesSold, 3);
    expect(snapshot.variants.first.name, 'Mayonnaise');
    expect(snapshot.variants.first.piecesSold, 2);
    expect(snapshot.transactions.single.paymentMethod, 'tunai');
  });

  test('changes the selected day at midnight', () async {
    var now = DateTime.now();
    late void Function() midnightCallback;
    final timer = Timer(const Duration(days: 1), () {});
    final controller = RecapController(
      database,
      now: () => now,
      scheduleTimer: (duration, callback) {
        midnightCallback = callback;
        return timer;
      },
    );
    addTearDown(controller.dispose);

    await database.saveTransaction(
      items: const [CartItem(productId: 1, quantity: 1)],
      paymentMethod: 'qris',
    );
    await controller.stream.first.timeout(const Duration(seconds: 2));

    now = DateTime(now.year, now.month, now.day + 1);
    midnightCallback();

    final nextDay = await controller.stream.first.timeout(
      const Duration(seconds: 2),
    );
    expect(nextDay.range.start, DateTime(now.year, now.month, now.day));
    expect(nextDay.summary.transactionCount, 0);
  });

  test('weekly recap includes Monday and excludes the next Monday', () async {
    final now = DateTime(2026, 1, 1, 12);
    await insertTransactionAt(
      database,
      DateTime(2025, 12, 28, 23, 59),
      'tunai',
      1,
    );
    await insertTransactionAt(database, DateTime(2025, 12, 29), 'tunai', 1);
    await insertTransactionAt(
      database,
      DateTime(2026, 1, 4, 23, 59),
      'qris',
      2,
    );
    await insertTransactionAt(database, DateTime(2026, 1, 5), 'qris', 1);
    final controller = controllerAt(database, now);
    addTearDown(controller.dispose);

    controller.selectPeriod(RecapPeriod.weekly);
    final snapshot = await controller.stream.first.timeout(
      const Duration(seconds: 2),
    );

    expect(snapshot.range.start, DateTime(2025, 12, 29));
    expect(snapshot.range.end, DateTime(2026, 1, 5));
    expect(snapshot.summary.totalAmount, 10500);
    expect(snapshot.summary.piecesSold, 3);
    expect(snapshot.summary.cashAmount, 3500);
    expect(snapshot.summary.qrisAmount, 7000);
    expect(snapshot.transactions, hasLength(2));
    expect(snapshot.dailyRevenue, hasLength(7));
    expect(snapshot.dailyRevenue.first.amount, 3500);
    expect(snapshot.dailyRevenue.last.amount, 7000);
    expect(await database.select(database.transactions).get(), hasLength(4));
  });

  test('monthly recap includes leap day and excludes the next month', () async {
    final now = DateTime(2024, 2, 29, 12);
    await insertTransactionAt(database, DateTime(2024, 1, 31), 'tunai', 1);
    await insertTransactionAt(database, DateTime(2024, 2, 1), 'tunai', 1);
    await insertTransactionAt(
      database,
      DateTime(2024, 2, 29, 23, 59),
      'qris',
      2,
    );
    await insertTransactionAt(database, DateTime(2024, 3, 1), 'qris', 1);
    final controller = controllerAt(database, now);
    addTearDown(controller.dispose);

    controller.selectPeriod(RecapPeriod.monthly);
    final snapshot = await controller.stream.first.timeout(
      const Duration(seconds: 2),
    );

    expect(snapshot.range.start, DateTime(2024, 2));
    expect(snapshot.range.end, DateTime(2024, 3));
    expect(snapshot.summary.transactionCount, 2);
    expect(snapshot.summary.totalAmount, 10500);
    expect(snapshot.dailyRevenue, hasLength(29));
    expect(snapshot.dailyRevenue.last.amount, 7000);
    expect(await database.select(database.transactions).get(), hasLength(4));
  });
}

RecapController controllerAt(AppDatabase database, DateTime now) =>
    RecapController(
      database,
      now: () => now,
      scheduleTimer: (_, _) => Timer(const Duration(days: 1), () {}),
    );

Future<void> insertTransactionAt(
  AppDatabase database,
  DateTime createdAt,
  String paymentMethod,
  int quantity,
) async {
  final total = 3500 * quantity;
  await database.transaction(() async {
    final id = await database
        .into(database.transactions)
        .insert(
          TransactionsCompanion.insert(
            totalAmount: total,
            paidAmount: paymentMethod == 'tunai' ? 100000 : total,
            changeAmount: paymentMethod == 'tunai' ? 100000 - total : 0,
            paymentMethod: paymentMethod,
            createdAt: Value(createdAt),
          ),
        );
    await database
        .into(database.transactionItems)
        .insert(
          TransactionItemsCompanion.insert(
            transactionId: id,
            productId: 1,
            quantity: quantity,
            subtotal: total,
          ),
        );
  });
}
