import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/database/database.dart';
import 'pos_cart_line.dart';
import 'pos_cart_synchronizer.dart';
import 'pos_payment_state.dart';
import 'pos_stock_tracker.dart';

class PosController extends ChangeNotifier {
  PosController(this._database) {
    _stockTracker = PosStockTracker(
      _database,
      onChanged: notifyListeners,
      onError: (error) => _syncMessage = 'Stok gagal dimuat: $error',
    );
    _productSubscription = _database.watchAllProducts().listen(_syncCart);
  }

  final AppDatabase _database;
  final Map<int, PosCartLine> _cart = {};
  late final PosStockTracker _stockTracker;
  StreamSubscription<List<Product>>? _productSubscription;
  final PosPaymentState _payment = PosPaymentState();

  bool _isSaving = false;
  String? _errorMessage;
  String? _syncMessage;

  List<PosCartLine> get cartItems => _cart.values.toList(growable: false);
  String get paymentMethod => _payment.paymentMethod;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get syncMessage => _syncMessage;
  int get totalItems =>
      _cart.values.fold(0, (sum, line) => sum + line.quantity);
  int get totalAmount =>
      _cart.values.fold(0, (sum, line) => sum + line.subtotal);
  int get paidAmount => _payment.effectivePaidAmount(totalAmount);

  int get changeAmount {
    if (paymentMethod == 'qris' || totalAmount == 0) {
      return 0;
    }
    return paidAmount >= totalAmount ? paidAmount - totalAmount : 0;
  }

  int get shortAmount => isPaymentShort ? totalAmount - paidAmount : 0;

  bool get isPaymentEnough =>
      cartItems.isNotEmpty &&
      (paymentMethod == 'qris' || paidAmount >= totalAmount);
  bool get isPaymentShort =>
      cartItems.isNotEmpty &&
      paymentMethod == 'tunai' &&
      paidAmount < totalAmount;
  bool get canSave => cartItems.isNotEmpty && isPaymentEnough && !_isSaving;

  int quantityFor(int productId) => _cart[productId]?.quantity ?? 0;
  int? remainingStockFor(int id) => _stockTracker.remainingFor(id);
  String? takeStockWarning() => _stockTracker.takeWarning();

  void addProduct(Product product) {
    if (!product.isActive) {
      _syncMessage = '${product.name} sedang habis dan tidak dapat ditambahkan';
      notifyListeners();
      return;
    }
    final existing = _cart[product.id];
    final currentQuantity = existing?.quantity ?? 0;
    final nextQuantity = currentQuantity + 1;
    _stockTracker.checkQuantity(product, currentQuantity, nextQuantity);
    _cart[product.id] = PosCartLine(product: product, quantity: nextQuantity);
    notifyListeners();
  }

  void removeProduct(int productId) {
    final existing = _cart[productId];
    if (existing == null) {
      return;
    }
    if (existing.quantity <= 1) {
      _cart.remove(productId);
    } else {
      _cart[productId] = PosCartLine(
        product: existing.product,
        quantity: existing.quantity - 1,
      );
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _payment.clearCartPayment();
    _errorMessage = null;
    notifyListeners();
  }

  void clearSyncMessage() {
    _syncMessage = null;
    notifyListeners();
  }

  void _syncCart(List<Product> products) {
    final message = PosCartSynchronizer.sync(_cart, products);
    if (message != null) {
      _syncMessage = message;
      notifyListeners();
    }
  }

  void setPaymentMethod(String method) {
    if (method != 'tunai' && method != 'qris') {
      return;
    }
    _payment.setPaymentMethod(method);
    _errorMessage = null;
    notifyListeners();
  }

  void setPaidAmount(int amount) {
    _payment.setPaidAmount(amount);
    _errorMessage = null;
    notifyListeners();
  }

  void addQuickCash(int amount) {
    _payment.addQuickCash(amount, totalAmount);
    _errorMessage = null;
    notifyListeners();
  }

  void resetPaidAmount() {
    _payment.resetPaidAmount();
    _errorMessage = null;
    notifyListeners();
  }

  void setExactCash() {
    if (paymentMethod == 'tunai') {
      _payment.setExactCash();
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<PosSaveResult?> saveTransaction() async {
    if (_isSaving) {
      return null;
    }
    if (cartItems.isEmpty) {
      _errorMessage = 'Keranjang masih kosong';
      notifyListeners();
      return null;
    }
    if (!isPaymentEnough) {
      _errorMessage = 'Uang pembeli belum cukup';
      notifyListeners();
      return null;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final transactionId = await _database.saveTransaction(
        items: cartItems
            .map(
              (line) =>
                  CartItem(productId: line.product.id, quantity: line.quantity),
            )
            .toList(growable: false),
        paymentMethod: paymentMethod,
        paidAmount: paidAmount,
      );
      final result = PosSaveResult(
        transactionId: transactionId,
        changeAmount: changeAmount,
      );
      _cart.clear();
      _payment.resetAfterSave();
      return result;
    } catch (error) {
      _errorMessage = 'Gagal menyimpan transaksi: $error';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_productSubscription?.cancel());
    _stockTracker.dispose();
    super.dispose();
  }
}
