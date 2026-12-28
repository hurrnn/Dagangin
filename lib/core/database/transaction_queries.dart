part of 'database.dart';

extension AppDatabaseTransactionQueries on AppDatabase {
  Future<TransactionDetail> getTransactionDetail(int transactionId) async {
    final transactionRow = await customSelect(
      '''
SELECT id, created_at, payment_method, total_amount, paid_amount, change_amount
FROM transactions
WHERE id = ?
''',
      variables: [Variable.withInt(transactionId)],
      readsFrom: {transactions},
    ).getSingle();
    final itemRows = await customSelect(
      '''
SELECT p.name AS product_name, ti.quantity, ti.subtotal
FROM transaction_items ti
INNER JOIN products p ON p.id = ti.product_id
WHERE ti.transaction_id = ?
ORDER BY p.name
''',
      variables: [Variable.withInt(transactionId)],
      readsFrom: {transactionItems, products},
    ).get();
    return TransactionDetail.fromRows(transactionRow, itemRows);
  }

  Future<void> deleteTransaction(int transactionId) async {
    await transaction(() async {
      await (delete(
        transactionItems,
      )..where((table) => table.transactionId.equals(transactionId))).go();
      final deleted = await (delete(
        transactions,
      )..where((table) => table.id.equals(transactionId))).go();
      if (deleted == 0) {
        throw StateError('Transaksi tidak ditemukan');
      }
    });
  }
}
