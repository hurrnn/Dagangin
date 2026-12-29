import 'backup_records.dart';
import 'backup_json.dart';

class BackupSnapshot {
  BackupSnapshot({
    required this.storeName,
    required List<BackupProduct> products,
    required List<BackupTransaction> transactions,
    required List<BackupTransactionItem> transactionItems,
    required List<BackupStockEntry> stockEntries,
  }) : products = List.unmodifiable(products),
       transactions = List.unmodifiable(transactions),
       transactionItems = List.unmodifiable(transactionItems),
       stockEntries = List.unmodifiable(stockEntries);

  final String storeName;
  final List<BackupProduct> products;
  final List<BackupTransaction> transactions;
  final List<BackupTransactionItem> transactionItems;
  final List<BackupStockEntry> stockEntries;

  factory BackupSnapshot.fromJson(Object? value) {
    final payload = BackupJson.object(value, 'data');
    final storeName = BackupJson.string(payload['storeName'], 'nama usaha');
    if (storeName.trim().isEmpty) {
      throw const FormatException('Nama usaha pada cadangan kosong');
    }
    final products = _readRows(payload['products'], BackupProduct.fromJson);
    final transactions = _readRows(
      payload['transactions'],
      BackupTransaction.fromJson,
    );
    final items = _readRows(
      payload['transactionItems'],
      BackupTransactionItem.fromJson,
    );
    final stock = _readRows(payload['stockEntries'], BackupStockEntry.fromJson);

    _requireUnique(products.map((row) => row.id), 'ID produk');
    _requireUnique(transactions.map((row) => row.id), 'ID transaksi');
    _requireUnique(items.map((row) => row.id), 'ID item');
    final stockKeys = stock.map((row) => '${row.productId}:${row.stockDate}');
    _requireUnique(stockKeys, 'tanggal stok per produk');
    final productIds = products.map((row) => row.id).toSet();
    final transactionIds = transactions.map((row) => row.id).toSet();
    for (final item in items) {
      if (!productIds.contains(item.productId) ||
          !transactionIds.contains(item.transactionId)) {
        throw const FormatException('Relasi item transaksi tidak valid');
      }
    }
    if (stock.any((entry) => !productIds.contains(entry.productId))) {
      throw const FormatException('Relasi stok ke produk tidak valid');
    }
    return BackupSnapshot(
      storeName: storeName.trim(),
      products: products,
      transactions: transactions,
      transactionItems: items,
      stockEntries: stock,
    );
  }

  Map<String, Object?> toJson() => {
    'storeName': storeName,
    'products': products.map((row) => row.toJson()).toList(),
    'transactions': transactions.map((row) => row.toJson()).toList(),
    'transactionItems': transactionItems.map((row) => row.toJson()).toList(),
    'stockEntries': stockEntries.map((row) => row.toJson()).toList(),
  };
}

List<T> _readRows<T>(Object? value, T Function(Object?) read) {
  if (value is! List<dynamic>) {
    throw const FormatException('Daftar pada cadangan tidak valid');
  }
  return value.map(read).toList(growable: false);
}

void _requireUnique(Iterable<Object> values, String label) {
  final list = values.toList();
  if (list.toSet().length != list.length) {
    throw FormatException('$label pada cadangan duplikat');
  }
}
