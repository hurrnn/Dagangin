import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/store_settings_controller.dart';
import '../domain/backup_records.dart';
import '../domain/backup_snapshot.dart';
import 'backup_codec.dart';

class BackupRepository {
  BackupRepository(this._database, [BackupCodec? codec])
    : _codec = codec ?? BackupCodec();

  final AppDatabase _database;
  final BackupCodec _codec;

  Future<List<int>> exportBackup() async => _database.transaction(() async {
    final products = await _database.select(_database.products).get();
    final transactions = await _database.select(_database.transactions).get();
    final items = await _database.select(_database.transactionItems).get();
    final stocks = await _database.select(_database.dailyStockEntries).get();
    final storeName =
        await _database.readStoreName() ??
        StoreSettingsController.defaultStoreName;
    return _codec.encode(
      BackupSnapshot(
        storeName: storeName,
        products: products
            .map(
              (row) => BackupProduct(
                id: row.id,
                name: row.name,
                price: row.price,
                isActive: row.isActive,
              ),
            )
            .toList(growable: false),
        transactions: transactions
            .map(
              (row) => BackupTransaction(
                id: row.id,
                totalAmount: row.totalAmount,
                paidAmount: row.paidAmount,
                changeAmount: row.changeAmount,
                paymentMethod: row.paymentMethod,
                createdAt: row.createdAt,
              ),
            )
            .toList(growable: false),
        transactionItems: items
            .map(
              (row) => BackupTransactionItem(
                id: row.id,
                transactionId: row.transactionId,
                productId: row.productId,
                quantity: row.quantity,
                subtotal: row.subtotal,
              ),
            )
            .toList(growable: false),
        stockEntries: stocks
            .map(
              (row) => BackupStockEntry(
                productId: row.productId,
                stockDate: row.stockDate,
                quantityMade: row.quantityMade,
              ),
            )
            .toList(growable: false),
      ),
    );
  });

  Future<String> importBackup(List<int> bytes) async {
    final snapshot = _codec.decode(bytes);
    await _database.transaction(() async {
      if ((await _database.select(_database.transactions).get()).isNotEmpty) {
        throw StateError('Impor hanya tersedia jika belum ada transaksi');
      }
      await _database.delete(_database.dailyStockEntries).go();
      await _database
          .update(_database.products)
          .write(const ProductsCompanion(isActive: Value(false)));
      for (final row in snapshot.products) {
        await _database
            .into(_database.products)
            .insertOnConflictUpdate(
              ProductsCompanion.insert(
                id: Value(row.id),
                name: row.name,
                price: row.price,
                isActive: Value(row.isActive),
              ),
            );
      }
      for (final row in snapshot.transactions) {
        await _database
            .into(_database.transactions)
            .insert(
              TransactionsCompanion.insert(
                id: Value(row.id),
                totalAmount: row.totalAmount,
                paidAmount: row.paidAmount,
                changeAmount: row.changeAmount,
                paymentMethod: row.paymentMethod,
                createdAt: Value(row.createdAt),
              ),
            );
      }
      for (final row in snapshot.transactionItems) {
        await _database
            .into(_database.transactionItems)
            .insert(
              TransactionItemsCompanion.insert(
                id: Value(row.id),
                transactionId: row.transactionId,
                productId: row.productId,
                quantity: row.quantity,
                subtotal: row.subtotal,
              ),
            );
      }
      for (final row in snapshot.stockEntries) {
        await _database
            .into(_database.dailyStockEntries)
            .insert(
              DailyStockEntriesCompanion.insert(
                productId: row.productId,
                stockDate: row.stockDate,
                quantityMade: row.quantityMade,
              ),
            );
      }
      await _database
          .into(_database.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              key: 'store_name',
              value: snapshot.storeName,
            ),
          );
    });
    return snapshot.storeName;
  }
}
