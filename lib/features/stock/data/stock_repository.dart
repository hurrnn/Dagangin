import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../domain/stock_day.dart';

class StockRepository {
  const StockRepository(this._database);

  final AppDatabase _database;

  Stream<StockDay> watchDay(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    final stockDate = _dateKey(start);
    return _database
        .customSelect(
          '''
SELECT p.id AS product_id, p.name AS product_name,
       ds.quantity_made AS quantity_made,
       COALESCE(SUM(CASE WHEN t.id IS NULL THEN 0 ELSE ti.quantity END), 0)
         AS quantity_sold
FROM products p
LEFT JOIN daily_stock_entries ds
  ON ds.product_id = p.id AND ds.stock_date = ?
LEFT JOIN transaction_items ti ON ti.product_id = p.id
LEFT JOIN transactions t
  ON t.id = ti.transaction_id AND t.created_at >= ? AND t.created_at < ?
GROUP BY p.id, p.name, ds.quantity_made
ORDER BY p.name COLLATE NOCASE
''',
          variables: [
            Variable.withString(stockDate),
            Variable.withDateTime(start),
            Variable.withDateTime(end),
          ],
          readsFrom: {
            _database.products,
            _database.dailyStockEntries,
            _database.transactionItems,
            _database.transactions,
          },
        )
        .watch()
        .map(
          (rows) => StockDay(
            date: start,
            variants: rows
                .map(
                  (row) => StockVariantDay(
                    productId: row.read<int>('product_id'),
                    productName: row.read<String>('product_name'),
                    quantityMade: row.read<int?>('quantity_made'),
                    quantitySold: row.read<int>('quantity_sold'),
                  ),
                )
                .toList(growable: false),
          ),
        );
  }

  Future<void> saveQuantityMade({
    required int productId,
    required DateTime day,
    required int quantity,
  }) async {
    if (quantity < 0) {
      throw ArgumentError('Jumlah dibuat tidak boleh kurang dari nol');
    }
    await _database
        .into(_database.dailyStockEntries)
        .insertOnConflictUpdate(
          DailyStockEntriesCompanion.insert(
            productId: productId,
            stockDate: _dateKey(day),
            quantityMade: quantity,
          ),
        );
  }

  Future<void> clearQuantityMade({
    required int productId,
    required DateTime day,
  }) async {
    await (_database.delete(_database.dailyStockEntries)
          ..where(
            (entry) =>
                entry.productId.equals(productId) &
                entry.stockDate.equals(_dateKey(day)),
          ))
        .go();
  }

  String _dateKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}
