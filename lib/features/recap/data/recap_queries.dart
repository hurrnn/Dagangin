import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../domain/recap_models.dart';
import '../domain/recap_period.dart';

extension RecapQueries on AppDatabase {
  Stream<RecapSummary> watchRecapSummary(RecapPeriodRange range) {
    final query = customSelect(
      '''
WITH period_transactions AS (
  SELECT id, total_amount, payment_method
  FROM transactions
  WHERE created_at >= ? AND created_at < ?
),
transaction_totals AS (
  SELECT
    COUNT(*) AS transaction_count,
    COALESCE(SUM(total_amount), 0) AS total_amount,
    COALESCE(SUM(CASE WHEN payment_method = 'tunai'
      THEN total_amount ELSE 0 END), 0) AS cash_amount,
    COALESCE(SUM(CASE WHEN payment_method = 'qris'
      THEN total_amount ELSE 0 END), 0) AS qris_amount,
    COALESCE(SUM(CASE WHEN payment_method = 'tunai' THEN 1 ELSE 0 END), 0)
      AS cash_count,
    COALESCE(SUM(CASE WHEN payment_method = 'qris' THEN 1 ELSE 0 END), 0)
      AS qris_count
  FROM period_transactions
),
item_totals AS (
  SELECT COALESCE(SUM(ti.quantity), 0) AS pieces_sold
  FROM transaction_items ti
  INNER JOIN period_transactions pt ON pt.id = ti.transaction_id
)
SELECT tt.*, it.pieces_sold
FROM transaction_totals tt CROSS JOIN item_totals it
''',
      variables: _rangeVariables(range),
      readsFrom: {transactions, transactionItems},
    );
    return query.watch().map((rows) => RecapSummary.fromRow(rows.single));
  }

  Stream<List<TopVariant>> watchTopVariants(RecapPeriodRange range) {
    final query = customSelect(
      '''
SELECT p.name, SUM(ti.quantity) AS pieces_sold
FROM transaction_items ti
INNER JOIN transactions t ON t.id = ti.transaction_id
INNER JOIN products p ON p.id = ti.product_id
WHERE t.created_at >= ? AND t.created_at < ?
GROUP BY p.id, p.name
ORDER BY pieces_sold DESC, p.name ASC
LIMIT 3
''',
      variables: _rangeVariables(range),
      readsFrom: {transactions, transactionItems, products},
    );
    return query.watch().map((rows) => rows.map(TopVariant.fromRow).toList());
  }

  Stream<List<RecapTransaction>> watchPeriodTransactions(
    RecapPeriodRange range,
  ) {
    final query = customSelect(
      '''
SELECT id, total_amount, payment_method, created_at
FROM transactions
WHERE created_at >= ? AND created_at < ?
ORDER BY created_at DESC
''',
      variables: _rangeVariables(range),
      readsFrom: {transactions},
    );
    return query.watch().map(
      (rows) => rows.map(RecapTransaction.fromRow).toList(),
    );
  }

  Stream<List<RecapDayRevenue>> watchDailyRevenue(RecapPeriodRange range) {
    final query = customSelect(
      '''
SELECT created_at, total_amount
FROM transactions
WHERE created_at >= ? AND created_at < ?
''',
      variables: _rangeVariables(range),
      readsFrom: {transactions},
    );
    return query.watch().map((rows) {
      final totals = {for (final day in range.days) day: 0};
      for (final row in rows) {
        final createdAt = row.read<DateTime>('created_at');
        final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
        totals[day] = (totals[day] ?? 0) + row.read<int>('total_amount');
      }
      final maximum = totals.values.fold<int>(0, (a, b) => a > b ? a : b);
      return range.days
          .map(
            (day) => RecapDayRevenue(
              day: day,
              amount: totals[day] ?? 0,
              barFraction: maximum == 0 ? 0 : (totals[day] ?? 0) / maximum,
            ),
          )
          .toList();
    });
  }
}

List<Variable<DateTime>> _rangeVariables(RecapPeriodRange range) => [
  Variable.withDateTime(range.start),
  Variable.withDateTime(range.end),
];
