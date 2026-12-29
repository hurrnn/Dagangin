import 'backup_json.dart';

class BackupProduct {
  const BackupProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.isActive,
  });

  final int id;
  final String name;
  final int price;
  final bool isActive;

  factory BackupProduct.fromJson(Object? value) {
    final row = BackupJson.object(value, 'produk');
    final name = BackupJson.string(row['name'], 'nama produk');
    final price = BackupJson.integer(row['price'], 'harga produk');
    if (name.trim().isEmpty || price <= 0) {
      throw const FormatException('Data produk pada cadangan tidak valid');
    }
    return BackupProduct(
      id: BackupJson.positiveInteger(row['id'], 'ID produk'),
      name: name,
      price: price,
      isActive: BackupJson.boolean(row['isActive'], 'status produk'),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'isActive': isActive,
  };
}

class BackupTransaction {
  const BackupTransaction({
    required this.id,
    required this.totalAmount,
    required this.paidAmount,
    required this.changeAmount,
    required this.paymentMethod,
    required this.createdAt,
  });

  final int id;
  final int totalAmount;
  final int paidAmount;
  final int changeAmount;
  final String paymentMethod;
  final DateTime createdAt;

  factory BackupTransaction.fromJson(Object? value) {
    final row = BackupJson.object(value, 'transaksi');
    final paymentMethod = BackupJson.string(
      row['paymentMethod'],
      'metode pembayaran',
    );
    if (!{'tunai', 'qris'}.contains(paymentMethod)) {
      throw const FormatException('Metode pembayaran cadangan tidak valid');
    }
    return BackupTransaction(
      id: BackupJson.positiveInteger(row['id'], 'ID transaksi'),
      totalAmount: BackupJson.nonNegativeInteger(
        row['totalAmount'],
        'total transaksi',
      ),
      paidAmount: BackupJson.nonNegativeInteger(
        row['paidAmount'],
        'uang dibayar',
      ),
      changeAmount: BackupJson.nonNegativeInteger(
        row['changeAmount'],
        'kembalian',
      ),
      paymentMethod: paymentMethod,
      createdAt: BackupJson.dateTime(row['createdAt'], 'waktu transaksi'),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'totalAmount': totalAmount,
    'paidAmount': paidAmount,
    'changeAmount': changeAmount,
    'paymentMethod': paymentMethod,
    'createdAt': createdAt.toIso8601String(),
  };
}

class BackupTransactionItem {
  const BackupTransactionItem({
    required this.id,
    required this.transactionId,
    required this.productId,
    required this.quantity,
    required this.subtotal,
  });

  final int id;
  final int transactionId;
  final int productId;
  final int quantity;
  final int subtotal;

  factory BackupTransactionItem.fromJson(Object? value) {
    final row = BackupJson.object(value, 'item transaksi');
    return BackupTransactionItem(
      id: BackupJson.positiveInteger(row['id'], 'ID item'),
      transactionId: BackupJson.positiveInteger(
        row['transactionId'],
        'ID transaksi item',
      ),
      productId: BackupJson.positiveInteger(row['productId'], 'ID produk item'),
      quantity: BackupJson.positiveInteger(row['quantity'], 'jumlah item'),
      subtotal: BackupJson.nonNegativeInteger(row['subtotal'], 'subtotal item'),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'transactionId': transactionId,
    'productId': productId,
    'quantity': quantity,
    'subtotal': subtotal,
  };
}

class BackupStockEntry {
  const BackupStockEntry({
    required this.productId,
    required this.stockDate,
    required this.quantityMade,
  });

  final int productId;
  final String stockDate;
  final int quantityMade;

  factory BackupStockEntry.fromJson(Object? value) {
    final row = BackupJson.object(value, 'stok');
    final date = BackupJson.string(row['stockDate'], 'tanggal stok');
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
        DateTime.tryParse(date) == null) {
      throw const FormatException('Tanggal stok pada cadangan tidak valid');
    }
    return BackupStockEntry(
      productId: BackupJson.positiveInteger(row['productId'], 'ID produk stok'),
      stockDate: date,
      quantityMade: BackupJson.nonNegativeInteger(
        row['quantityMade'],
        'jumlah stok dibuat',
      ),
    );
  }

  Map<String, Object?> toJson() => {
    'productId': productId,
    'stockDate': stockDate,
    'quantityMade': quantityMade,
  };
}
