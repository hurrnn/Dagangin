import 'package:drift/drift.dart';

class RecapSummary {
  const RecapSummary({
    required this.transactionCount,
    required this.totalAmount,
    required this.piecesSold,
    required this.cashAmount,
    required this.qrisAmount,
    required this.cashCount,
    required this.qrisCount,
  });

  factory RecapSummary.fromRow(QueryRow row) => RecapSummary(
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

class RecapDayRevenue {
  const RecapDayRevenue({
    required this.day,
    required this.amount,
    required this.barFraction,
  });

  final DateTime day;
  final int amount;
  final double barFraction;
}
