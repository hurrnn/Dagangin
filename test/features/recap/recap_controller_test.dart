import 'dart:async';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/recap/controllers/recap_controller.dart';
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
    expect(nextDay.day, now);
    expect(nextDay.summary.transactionCount, 0);
  });
}
