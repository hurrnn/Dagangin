import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:async';

import 'package:aplikasi_dagang/features/recap/data/recap_queries.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('seeds the seven risol products', () async {
    final products = await database.watchActiveProducts().first;

    expect(products, hasLength(7));
    expect(products.map((product) => product.name), contains('Mayonnaise'));
    expect(
      products.map((product) => product.name),
      contains('Ayam Suwir Pedas'),
    );
  });

  test('saves transaction items and calculates change', () async {
    final transactionId = await database.saveTransaction(
      items: const [
        CartItem(productId: 1, quantity: 2),
        CartItem(productId: 7, quantity: 1),
      ],
      paymentMethod: 'tunai',
      paidAmount: 20000,
    );

    final transaction = await (database.select(
      database.transactions,
    )..where((table) => table.id.equals(transactionId))).getSingle();
    final items = await (database.select(
      database.transactionItems,
    )..where((table) => table.transactionId.equals(transactionId))).get();

    expect(transaction.totalAmount, 11000);
    expect(transaction.paidAmount, 20000);
    expect(transaction.changeAmount, 9000);
    expect(items, hasLength(2));
    expect(items.firstWhere((item) => item.productId == 1).subtotal, 7000);
    expect(items.firstWhere((item) => item.productId == 7).subtotal, 4000);
  });

  test('calculateChange rejects insufficient cash', () {
    expect(calculateChange(11000, 20000), 9000);
    expect(() => calculateChange(11000, 10000), throwsArgumentError);
  });

  test('QRIS uses total as paid amount and zero change', () async {
    final transactionId = await database.saveTransaction(
      items: const [CartItem(productId: 1, quantity: 1)],
      paymentMethod: 'qris',
    );

    final transaction = await (database.select(
      database.transactions,
    )..where((table) => table.id.equals(transactionId))).getSingle();

    expect(transaction.paidAmount, 3500);
    expect(transaction.changeAmount, 0);
  });

  test('gets transaction detail and deletes transaction atomically', () async {
    final transactionId = await database.saveTransaction(
      items: const [
        CartItem(productId: 1, quantity: 2),
        CartItem(productId: 7, quantity: 1),
      ],
      paymentMethod: 'tunai',
      paidAmount: 20000,
    );

    final detail = await database.getTransactionDetail(transactionId);
    expect(detail.totalAmount, 11000);
    expect(detail.paidAmount, 20000);
    expect(detail.changeAmount, 9000);
    expect(detail.items, hasLength(2));
    expect(
      detail.items
          .firstWhere((item) => item.productName == 'Mayonnaise')
          .subtotal,
      7000,
    );

    final range = RecapPeriodRange.forPeriod(RecapPeriod.daily, DateTime.now());
    final recapIterator = StreamIterator(database.watchRecapSummary(range));
    await recapIterator.moveNext();
    expect(recapIterator.current.transactionCount, 1);
    final variantsIterator = StreamIterator(database.watchTopVariants(range));
    await variantsIterator.moveNext();
    expect(variantsIterator.current, hasLength(2));
    final historyIterator = StreamIterator(
      database.watchPeriodTransactions(range),
    );
    await historyIterator.moveNext();
    expect(historyIterator.current, hasLength(1));

    await database.deleteTransaction(transactionId);

    final transactionRows = await (database.select(
      database.transactions,
    )..where((table) => table.id.equals(transactionId))).get();
    final itemRows = await (database.select(
      database.transactionItems,
    )..where((table) => table.transactionId.equals(transactionId))).get();
    expect(transactionRows, isEmpty);
    expect(itemRows, isEmpty);

    await recapIterator.moveNext();
    expect(recapIterator.current.transactionCount, 0);
    expect(recapIterator.current.totalAmount, 0);
    expect(recapIterator.current.piecesSold, 0);
    await variantsIterator.moveNext();
    expect(variantsIterator.current, isEmpty);
    await historyIterator.moveNext();
    expect(historyIterator.current, isEmpty);
    await recapIterator.cancel();
    await variantsIterator.cancel();
    await historyIterator.cancel();
  });
}
