import 'dart:convert';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/backup/data/backup_repository.dart';
import 'package:aplikasi_dagang/features/stock/data/stock_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase source;
  AppDatabase? destination;
  late bool sourceOpen;

  setUp(() {
    source = AppDatabase(NativeDatabase.memory());
    sourceOpen = true;
    destination = null;
  });

  tearDown(() async {
    if (sourceOpen) await source.close();
    await destination?.close();
  });

  test('export then import preserves records and calculated totals', () async {
    await source.saveStoreName('Warung Pagi');
    final extraProduct = await source.addProduct(
      name: 'Risol Keju',
      price: 4000,
    );
    final transactionId = await source.saveTransaction(
      items: const [
        CartItem(productId: 1, quantity: 2),
        CartItem(productId: 8, quantity: 1),
      ],
      paymentMethod: 'qris',
    );
    await source.editProduct(productId: 1, name: 'Mayonnaise', price: 5000);
    final today = DateTime.now();
    await source
        .into(source.dailyStockEntries)
        .insert(
          DailyStockEntriesCompanion.insert(
            productId: extraProduct,
            stockDate: _dateKey(today),
            quantityMade: 5,
          ),
        );

    final bytes = await BackupRepository(source).exportBackup();
    await source.close();
    sourceOpen = false;
    destination = AppDatabase(NativeDatabase.memory());
    final target = destination!;
    final importedName = await BackupRepository(target).importBackup(bytes);
    final transactions = await target.select(target.transactions).get();
    final items = await target.select(target.transactionItems).get();
    final products = await target.select(target.products).get();
    final stock = await StockRepository(target).watchDay(today).first;

    expect(importedName, 'Warung Pagi');
    expect(await target.readStoreName(), 'Warung Pagi');
    expect(products, hasLength(8));
    expect(transactions, hasLength(1));
    expect(transactions.single.id, transactionId);
    expect(transactions.single.totalAmount, 11000);
    expect(items.map((item) => item.subtotal), containsAll([7000, 4000]));
    expect(stock.totalMade, 5);
    expect(stock.totalSold, 1);
    expect(stock.totalRemaining, 4);
  });

  test(
    'corrupt backup is rejected without changing destination data',
    () async {
      final bytes = await BackupRepository(source).exportBackup();
      await source.close();
      sourceOpen = false;
      destination = AppDatabase(NativeDatabase.memory());
      final target = destination!;
      final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final payload = envelope['payload'] as Map<String, dynamic>;
      final products = payload['products'] as List<dynamic>;
      (products.first as Map<String, dynamic>)['price'] = 1;

      await expectLater(
        BackupRepository(
          target,
        ).importBackup(utf8.encode(jsonEncode(envelope))),
        throwsFormatException,
      );
      expect(await target.select(target.transactions).get(), isEmpty);
      expect(await target.select(target.products).get(), hasLength(7));
      expect(await target.readStoreName(), isNull);
    },
  );

  test('refuses import when any transaction already exists', () async {
    final bytes = await BackupRepository(source).exportBackup();
    await source.close();
    sourceOpen = false;
    destination = AppDatabase(NativeDatabase.memory());
    final target = destination!;
    await target.saveTransaction(
      items: const [CartItem(productId: 1, quantity: 1)],
      paymentMethod: 'qris',
    );

    await expectLater(
      BackupRepository(target).importBackup(bytes),
      throwsStateError,
    );
    expect(await target.select(target.transactions).get(), hasLength(1));
    expect(await target.select(target.products).get(), hasLength(7));
  });
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
