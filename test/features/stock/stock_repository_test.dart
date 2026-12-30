import 'dart:async';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/stock/data/stock_repository.dart';
import 'package:aplikasi_dagang/features/stock/domain/stock_date_selection.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late StockRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = StockRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'tracks daily production, sales, corrections, and cancellations',
    () async {
      final today = DateTime.now();
      final day = DateTime(today.year, today.month, today.day);
      await repository.saveQuantityMade(productId: 1, day: day, quantity: 10);
      await repository.saveQuantityMade(productId: 2, day: day, quantity: 4);
      await repository.saveQuantityMade(productId: 4, day: day, quantity: 0);

      final iterator = StreamIterator(repository.watchDay(day));
      await iterator.moveNext();
      expect(iterator.current.totalMade, 14);
      expect(iterator.current.totalSold, 0);
      expect(iterator.current.totalRemaining, 14);
      expect(
        iterator.current.variants
            .firstWhere((variant) => variant.productId == 4)
            .remaining,
        0,
      );
      expect(
        iterator.current.variants
            .firstWhere((variant) => variant.productId == 3)
            .remaining,
        isNull,
      );

      await repository.saveQuantityMade(productId: 1, day: day, quantity: 12);
      await iterator.moveNext();
      expect(iterator.current.totalMade, 16);

      final transactionId = await database.saveTransaction(
        items: const [
          CartItem(productId: 1, quantity: 3),
          CartItem(productId: 2, quantity: 5),
          CartItem(productId: 3, quantity: 2),
        ],
        paymentMethod: 'qris',
      );
      await iterator.moveNext();
      expect(iterator.current.totalSold, 8);
      expect(iterator.current.totalRemaining, 8);
      expect(
        iterator.current.variants
            .firstWhere((variant) => variant.productId == 2)
            .remaining,
        -1,
      );

      await database.deleteTransaction(transactionId);
      await iterator.moveNext();
      expect(iterator.current.totalSold, 0);
      expect(iterator.current.totalRemaining, 16);

      final yesterday = DateTime(day.year, day.month, day.day - 1);
      final yesterdaySnapshot = await repository.watchDay(yesterday).first;
      expect(yesterdaySnapshot.totalMade, 0);
      expect(
        yesterdaySnapshot.variants.every(
          (variant) => variant.quantityMade == null,
        ),
        isTrue,
      );
      await iterator.cancel();
    },
  );

  test('rejects negative production quantity', () async {
    expect(
      repository.saveQuantityMade(
        productId: 1,
        day: DateTime.now(),
        quantity: -1,
      ),
      throwsArgumentError,
    );
  });

  test('today sales do not reduce tomorrow stock', () async {
    final product = (await database.watchActiveProducts().first).first;
    final transactionId = await database.saveTransaction(
      items: [CartItem(productId: product.id, quantity: 2)],
      paymentMethod: 'qris',
    );
    final transaction = await (database.select(database.transactions)
          ..where((row) => row.id.equals(transactionId)))
        .getSingle();
    final today = DateTime(
      transaction.createdAt.year,
      transaction.createdAt.month,
      transaction.createdAt.day,
    );
    final tomorrow = StockDateSelection.tomorrow.dateFrom(today);
    await repository.saveQuantityMade(
      productId: product.id,
      day: today,
      quantity: 5,
    );
    await repository.saveQuantityMade(
      productId: product.id,
      day: tomorrow,
      quantity: 7,
    );

    final todayStock = await repository.watchDay(today).first;
    final tomorrowStock = await repository.watchDay(tomorrow).first;

    expect(
      todayStock.variants
          .firstWhere((variant) => variant.productId == product.id)
          .quantitySold,
      2,
    );
    expect(
      tomorrowStock.variants
          .firstWhere((variant) => variant.productId == product.id)
          .quantitySold,
      0,
    );
    expect(
      tomorrowStock.variants
          .firstWhere((variant) => variant.productId == product.id)
          .remaining,
      7,
    );
  });

  test('clearing a stock entry only removes its selected date entry', () async {
    final product = (await database.watchActiveProducts().first).first;
    final transactionId = await database.saveTransaction(
      items: [CartItem(productId: product.id, quantity: 1)],
      paymentMethod: 'qris',
    );
    final transaction = await (database.select(database.transactions)
          ..where((row) => row.id.equals(transactionId)))
        .getSingle();
    final today = DateTime(
      transaction.createdAt.year,
      transaction.createdAt.month,
      transaction.createdAt.day,
    );
    final tomorrow = StockDateSelection.tomorrow.dateFrom(today);
    await repository.saveQuantityMade(
      productId: product.id,
      day: today,
      quantity: 4,
    );
    await repository.saveQuantityMade(
      productId: product.id,
      day: tomorrow,
      quantity: 9,
    );

    await repository.clearQuantityMade(productId: product.id, day: today);

    final todayVariant = (await repository.watchDay(today).first).variants
        .firstWhere((variant) => variant.productId == product.id);
    final tomorrowVariant = (await repository.watchDay(tomorrow).first).variants
        .firstWhere((variant) => variant.productId == product.id);
    expect(todayVariant.quantityMade, isNull);
    expect(tomorrowVariant.quantityMade, 9);
    expect(await database.select(database.transactions).get(), hasLength(1));
    expect(await database.select(database.transactionItems).get(), hasLength(1));
  });
}
