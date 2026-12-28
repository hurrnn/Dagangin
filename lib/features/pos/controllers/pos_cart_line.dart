import '../../../core/database/database.dart';

class PosCartLine {
  const PosCartLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;
  int get subtotal => product.price * quantity;
}

class PosSaveResult {
  const PosSaveResult({
    required this.transactionId,
    required this.changeAmount,
  });

  final int transactionId;
  final int changeAmount;
}
