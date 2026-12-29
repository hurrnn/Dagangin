import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/recap/data/recap_queries.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> expectMigratedRecap({
  required AppDatabase database,
  required RecapPeriod period,
  required DateTime anchor,
  required List<int> transactionIds,
  required int amount,
  required int pieces,
  required int cash,
  required int qris,
  required List<String> topVariants,
  Map<String, int> dailyRevenue = const {},
}) async {
  final range = RecapPeriodRange.forPeriod(period, anchor);
  final summary = await database.watchRecapSummary(range).first;
  expect(summary.transactionCount, transactionIds.length);
  expect(summary.totalAmount, amount);
  expect(summary.piecesSold, pieces);
  expect(summary.cashAmount, cash);
  expect(summary.qrisAmount, qris);
  final variants = await database.watchTopVariants(range).first;
  expect(
    variants.map((variant) => '${variant.name}:${variant.piecesSold}'),
    topVariants,
  );
  final history = await database.watchPeriodTransactions(range).first;
  expect(
    history.map((transaction) => transaction.id),
    unorderedEquals(transactionIds),
  );

  if (dailyRevenue.isNotEmpty) {
    final revenues = await database.watchDailyRevenue(range).first;
    for (final entry in dailyRevenue.entries) {
      final day = revenues.singleWhere(
        (revenue) => _dateKey(revenue.day) == entry.key,
      );
      expect(day.amount, entry.value);
    }
  }
}

String legacyDateKey(DateTime date) => _dateKey(date);

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
