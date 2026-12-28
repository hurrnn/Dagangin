import 'package:drift/drift.dart';

class CartItem {
  const CartItem({required this.productId, required this.quantity});

  final int productId;
  final int quantity;
}

int calculateChange(int totalAmount, int paidAmount) {
  if (paidAmount < totalAmount) {
    throw ArgumentError('Uang pembeli kurang dari total');
  }
  return paidAmount - totalAmount;
}

class DailyRecap {
  const DailyRecap({
    required this.transactionCount,
    required this.totalAmount,
    required this.piecesSold,
    required this.cashAmount,
    required this.qrisAmount,
    required this.cashCount,
    required this.qrisCount,
  });

  factory DailyRecap.fromRow(QueryRow row) => DailyRecap(
    transactionCount: row.read<int>('transaction_count'),
    totalAmount: row.read<int>('total_amount'),
    piecesSold: row.read<int>('pieces_sold'),
    cashAmount: row.read<int>('cash_amount'),
    qrisAmount: row.read<int>('qris_amount'),
    cashCount: row.read<int>('cash_count'),
    qrisCount: row.read<int>('qris_count'),
  );

  final int transactionCount;
  final int totalAmount;
  final int piecesSold;
  final int cashAmount;
  final int qrisAmount;
  final int cashCount;
  final int qrisCount;
}

class TopVariant {
  const TopVariant({required this.name, required this.piecesSold});

  factory TopVariant.fromRow(QueryRow row) => TopVariant(
    name: row.read<String>('name'),
    piecesSold: row.read<int>('pieces_sold'),
  );

  final String name;
  final int piecesSold;
}

class RecapTransaction {
  const RecapTransaction({
    required this.id,
    required this.totalAmount,
    required this.paymentMethod,
    required this.createdAt,
  });

  factory RecapTransaction.fromRow(QueryRow row) => RecapTransaction(
    id: row.read<int>('id'),
    totalAmount: row.read<int>('total_amount'),
    paymentMethod: row.read<String>('payment_method'),
    createdAt: row.read<DateTime>('created_at'),
  );

  final int id;
  final int totalAmount;
  final String paymentMethod;
  final DateTime createdAt;
}

class TransactionDetail {
  const TransactionDetail({
    required this.id,
    required this.createdAt,
    required this.paymentMethod,
    required this.totalAmount,
    required this.paidAmount,
    required this.changeAmount,
    required this.items,
  });

  factory TransactionDetail.fromRows(
    QueryRow transactionRow,
    List<QueryRow> itemRows,
  ) => TransactionDetail(
    id: transactionRow.read<int>('id'),
    createdAt: transactionRow.read<DateTime>('created_at'),
    paymentMethod: transactionRow.read<String>('payment_method'),
    totalAmount: transactionRow.read<int>('total_amount'),
    paidAmount: transactionRow.read<int>('paid_amount'),
    changeAmount: transactionRow.read<int>('change_amount'),
    items: itemRows.map(TransactionDetailItem.fromRow).toList(),
  );

  final int id;
  final DateTime createdAt;
  final String paymentMethod;
  final int totalAmount;
  final int paidAmount;
  final int changeAmount;
  final List<TransactionDetailItem> items;
}

class TransactionDetailItem {
  const TransactionDetailItem({
    required this.productName,
    required this.quantity,
    required this.subtotal,
  });

  factory TransactionDetailItem.fromRow(QueryRow row) => TransactionDetailItem(
    productName: row.read<String>('product_name'),
    quantity: row.read<int>('quantity'),
    subtotal: row.read<int>('subtotal'),
  );

  final String productName;
  final int quantity;
  final int subtotal;
}
