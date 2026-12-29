import 'dart:io';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:aplikasi_dagang/features/stock/data/stock_repository.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

import 'legacy_recap_expectations.dart';

void expectLegacyV1Storage(File file) {
  final database = sqlite3.open(file.path);
  expect(database.select('PRAGMA user_version').single['user_version'], 1);
  expect(
    database
        .select(
          'SELECT typeof(created_at) AS storage_type FROM transactions '
          'LIMIT 1',
        )
        .single['storage_type'],
    'integer',
  );
  database.close();
}

Future<void> expectLegacyV1Totals(
  File file,
  RecapPeriodRange range,
  int count,
  int amount,
  int pieces,
  int cash,
  int qris,
) async {
  final database = sqlite3.open(file.path);
  final rows = database.select(
    '''
SELECT COUNT(*) AS count, SUM(total_amount) AS amount,
       SUM(CASE WHEN payment_method = 'tunai' THEN total_amount ELSE 0 END)
         AS cash,
       SUM(CASE WHEN payment_method = 'qris' THEN total_amount ELSE 0 END)
         AS qris,
       (SELECT SUM(quantity) FROM transaction_items i
        JOIN transactions t ON t.id = i.transaction_id
        WHERE t.created_at >= ? AND t.created_at < ?) AS pieces
FROM transactions WHERE created_at >= ? AND created_at < ?
''',
    [
      _seconds(range.start),
      _seconds(range.end),
      _seconds(range.start),
      _seconds(range.end),
    ],
  );
  final row = rows.single;
  database.close();
  expect(row['count'], count);
  expect(row['amount'], amount);
  expect(row['pieces'], pieces);
  expect(row['cash'], cash);
  expect(row['qris'], qris);
}

Future<void> expectAllMigratedRecaps(
  AppDatabase database,
  DateTime today,
  DateTime yesterday,
) async {
  final revenues = {
    legacyDateKey(yesterday): 24500,
    legacyDateKey(today): 23500,
  };
  await _expectOne(database, RecapPeriod.daily, yesterday, true);
  await _expectOne(database, RecapPeriod.daily, today, false);
  await _expectOne(
    database,
    RecapPeriod.weekly,
    today,
    false,
    dailyRevenue: revenues,
  );
  await _expectOne(
    database,
    RecapPeriod.monthly,
    today,
    false,
    dailyRevenue: revenues,
  );
}

Future<void> _expectOne(
  AppDatabase database,
  RecapPeriod period,
  DateTime anchor,
  bool yesterday, {
  Map<String, int> dailyRevenue = const {},
}) async {
  final daily = period == RecapPeriod.daily;
  await expectMigratedRecap(
    database: database,
    period: period,
    anchor: anchor,
    transactionIds: yesterday
        ? [101, 102]
        : daily
        ? [103, 104]
        : [101, 102, 103, 104],
    amount: yesterday
        ? 24500
        : daily
        ? 23500
        : 48000,
    pieces: daily ? 6 : 12,
    cash: yesterday
        ? 13000
        : daily
        ? 8500
        : 21500,
    qris: yesterday
        ? 11500
        : daily
        ? 15000
        : 26500,
    topVariants: yesterday
        ? ['Matcha:2', 'Mayonnaise:2', 'Ayam Suwir Pedas:1']
        : daily
        ? ['Mentai:3', 'Mayonnaise:2', 'Ayam Suwir Pedas:1']
        : ['Mayonnaise:4', 'Mentai:4', 'Ayam Suwir Pedas:2'],
    dailyRevenue: dailyRevenue,
  );
}

Future<void> verifyMigratedStockAndCancellation(
  AppDatabase database,
  DateTime today,
) async {
  final stock = StockRepository(database);
  await stock.saveQuantityMade(productId: 2, day: today, quantity: 10);
  final saleId = await database.saveTransaction(
    items: const [CartItem(productId: 2, quantity: 2)],
    paymentMethod: 'qris',
  );
  expect((await stock.watchDay(today).first).totalRemaining, 5);
  await database.deleteTransaction(saleId);
  final afterCancel = await stock.watchDay(today).first;
  expect(afterCancel.totalSold, 3);
  expect(afterCancel.totalRemaining, 7);
  expect(await database.select(database.transactions).get(), hasLength(4));
}

int _seconds(DateTime value) => value.millisecondsSinceEpoch ~/ 1000;
