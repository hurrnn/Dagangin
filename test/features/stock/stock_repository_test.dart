import 'dart:async';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/stock/data/stock_repository.dart';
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
}
