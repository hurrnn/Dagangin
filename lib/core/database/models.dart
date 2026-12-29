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
