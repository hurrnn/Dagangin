part of 'database.dart';

extension AppDatabaseDailyRecapQueries on AppDatabase {
  Stream<DailyRecap> watchDailyRecap({DateTime? now}) {
    final range = _dayRange(now ?? DateTime.now());
    final query = customSelect(
      '''
WITH daily_transactions AS (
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
  FROM daily_transactions
),
item_totals AS (
  SELECT COALESCE(SUM(ti.quantity), 0) AS pieces_sold
  FROM transaction_items ti
  INNER JOIN daily_transactions dt ON dt.id = ti.transaction_id
)
SELECT tt.*, it.pieces_sold
FROM transaction_totals tt CROSS JOIN item_totals it
''',
      variables: [
        Variable.withDateTime(range.start),
        Variable.withDateTime(range.end),
      ],
      readsFrom: {transactions, transactionItems},
    );
    return query.watch().map((rows) => DailyRecap.fromRow(rows.single));
  }

  Stream<List<TopVariant>> watchTopVariants({DateTime? now}) {
    final range = _dayRange(now ?? DateTime.now());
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
      variables: [
        Variable.withDateTime(range.start),
        Variable.withDateTime(range.end),
      ],
      readsFrom: {transactions, transactionItems, products},
    );
    return query.watch().map((rows) => rows.map(TopVariant.fromRow).toList());
  }

  Stream<List<RecapTransaction>> watchRecentTransactions({DateTime? now}) {
    final range = _dayRange(now ?? DateTime.now());
    final query = customSelect(
      '''
SELECT id, total_amount, payment_method, created_at
FROM transactions
WHERE created_at >= ? AND created_at < ?
ORDER BY created_at DESC
LIMIT 10
''',
      variables: [
        Variable.withDateTime(range.start),
        Variable.withDateTime(range.end),
      ],
      readsFrom: {transactions},
    );
    return query.watch().map(
      (rows) => rows.map(RecapTransaction.fromRow).toList(),
    );
  }
}

({DateTime start, DateTime end}) _dayRange(DateTime current) {
  final start = DateTime(current.year, current.month, current.day);
  return (start: start, end: start.add(const Duration(days: 1)));
}
