import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/pos/controllers/pos_controller.dart';
import 'package:aplikasi_dagang/features/stock/data/stock_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late PosController controller;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    controller = PosController(database);
    await database.watchActiveProducts().first;
  });

  tearDown(() async {
    controller.dispose();
    await database.close();
  });

  test('cart adds, removes, and clears items', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );

    controller.addProduct(product);
    controller.addProduct(product);
    controller.removeProduct(product.id);

    expect(controller.totalItems, 1);
    expect(controller.totalAmount, 3500);
    controller.removeProduct(product.id);
    expect(controller.cartItems, isEmpty);

    controller.addProduct(product);
    controller.clearCart();
    expect(controller.cartItems, isEmpty);
  });

  test('warns when a tracked stock is exceeded but keeps the order', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    await StockRepository(
      database,
    ).saveQuantityMade(productId: product.id, day: DateTime.now(), quantity: 2);
    await pumpEventQueue();

    controller.addProduct(product);
    controller.addProduct(product);
    expect(controller.takeStockWarning(), isNull);
    controller.addProduct(product);

    expect(controller.takeStockWarning(), contains('melebihi sisa stok 2 pcs'));
    expect(controller.quantityFor(product.id), 3);
    expect(controller.totalItems, 3);
    expect(controller.takeStockWarning(), isNull);
  });

  test('cash change updates in real time', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    controller.addProduct(product);
    controller.addProduct(product);

    controller.setPaidAmount(10000);
    expect(controller.totalAmount, 7000);
    expect(controller.changeAmount, 3000);
    expect(controller.isPaymentEnough, isTrue);

    controller.setPaidAmount(5000);
    expect(controller.isPaymentShort, isTrue);
    controller.setExactCash();
    expect(controller.paidAmount, 7000);
    expect(controller.changeAmount, 0);

    controller.addProduct(product);
    expect(controller.paidAmount, 10500);
    expect(controller.changeAmount, 0);
  });

  test('quick cash accumulates and reset clears paid amount', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    controller.addProduct(product);

    controller.addQuickCash(50000);
    controller.addQuickCash(5000);
    expect(controller.paidAmount, 55000);
    expect(controller.changeAmount, 51500);

    controller.resetPaidAmount();
    controller.addQuickCash(5000);
    controller.addQuickCash(2000);
    controller.addQuickCash(500);
    expect(controller.paidAmount, 7500);
    expect(controller.changeAmount, 4000);
  });

  test('exact cash exits mode after quick cash or manual input', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    controller.addProduct(product);

    controller.setExactCash();
    expect(controller.paidAmount, 3500);
    controller.addQuickCash(500);
    expect(controller.paidAmount, 4000);

    controller.setExactCash();
    controller.setPaidAmount(5000);
    expect(controller.paidAmount, 5000);
    controller.addProduct(product);
    expect(controller.paidAmount, 5000);
  });

  test('QRIS uses total and zero change', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    controller.addProduct(product);
    controller.setPaymentMethod('qris');

    expect(controller.paidAmount, 3500);
    expect(controller.changeAmount, 0);
    expect(controller.canSave, isTrue);
  });

  test('save succeeds and resets cart and payment', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    controller.addProduct(product);
    controller.setPaidAmount(5000);

    final result = await controller.saveTransaction();

    expect(result, isNotNull);
    expect(result!.changeAmount, 1500);
    expect(controller.cartItems, isEmpty);
    expect(controller.paidAmount, 0);
    expect(controller.paymentMethod, 'tunai');
  });

  test('insufficient cash keeps cart and exposes error', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    controller.addProduct(product);
    controller.setPaidAmount(3000);

    final result = await controller.saveTransaction();

    expect(result, isNull);
    expect(controller.cartItems, hasLength(1));
    expect(controller.errorMessage, contains('belum cukup'));
  });

  test('cart syncs price changes and removes inactive products', () async {
    final product = await database.watchActiveProducts().first.then(
      (items) => items.first,
    );
    controller.addProduct(product);

    await database.editProduct(
      productId: product.id,
      name: product.name,
      price: 4500,
    );
    await pumpEventQueue();

    expect(controller.totalAmount, 4500);
    expect(controller.syncMessage, contains('diperbarui'));

    await database.setProductActive(productId: product.id, isActive: false);
    await pumpEventQueue();

    expect(controller.cartItems, isEmpty);
    expect(controller.syncMessage, contains('habis'));
  });
}
