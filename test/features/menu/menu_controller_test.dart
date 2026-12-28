import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/menu/controllers/menu_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late MenuController controller;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    controller = MenuController(database);
    await database.watchAllProducts().first;
  });

  tearDown(() async {
    controller.dispose();
    await database.close();
  });

  test('adds a valid product and trims the name', () async {
    final error = await controller.addProduct(
      name: '  Sosis Keju  ',
      priceText: '4500',
    );

    expect(error, isNull);
    final products = await database.watchAllProducts().first;
    expect(products.map((product) => product.name), contains('Sosis Keju'));
  });

  test('rejects empty or spaced-only names', () async {
    expect(
      await controller.addProduct(name: '   ', priceText: '4500'),
      contains('wajib diisi'),
    );
    expect(
      await controller.addProduct(name: 'A', priceText: '4500'),
      contains('minimal 2'),
    );
  });

  test('rejects duplicate names case-insensitively', () async {
    final error = await controller.addProduct(
      name: '  mEnTaI ',
      priceText: '4500',
    );

    expect(error, contains('sudah digunakan'));
  });

  test('allows editing a product with its own name', () async {
    final product = await database.watchAllProducts().first.then(
      (items) => items.first,
    );

    final error = await controller.editProduct(
      productId: product.id,
      name: '  ${product.name.toUpperCase()} ',
      priceText: '4000',
    );

    expect(error, isNull);
    final updated = await database.watchAllProducts().first.then(
      (items) => items.firstWhere((item) => item.id == product.id),
    );
    expect(updated.name, product.name.toUpperCase());
    expect(updated.price, 4000);
  });

  test('rejects editing to another product name', () async {
    final product = await database.watchAllProducts().first.then(
      (items) => items.first,
    );

    final error = await controller.editProduct(
      productId: product.id,
      name: 'mentai',
      priceText: '4000',
    );

    expect(error, contains('sudah digunakan'));
  });

  test('rejects zero, negative, empty, and text prices', () async {
    for (final price in ['0', '-100', '', 'abc']) {
      final error = await controller.addProduct(
        name: 'Produk $price',
        priceText: price,
      );
      expect(error, contains('Harga'));
    }
  });

  test('toggles active and inactive status', () async {
    var product = await database.watchAllProducts().first.then(
      (items) => items.first,
    );

    expect(await controller.toggleProduct(product), isNull);
    product = await database.watchAllProducts().first.then(
      (items) => items.firstWhere((item) => item.id == product.id),
    );
    expect(product.isActive, isFalse);

    expect(await controller.toggleProduct(product), isNull);
    product = await database.watchAllProducts().first.then(
      (items) => items.firstWhere((item) => item.id == product.id),
    );
    expect(product.isActive, isTrue);
  });

  test('editing price does not change old transaction snapshots', () async {
    final product = await database.watchAllProducts().first.then(
      (items) => items.first,
    );
    final transactionId = await database.saveTransaction(
      items: [CartItem(productId: product.id, quantity: 1)],
      paymentMethod: 'qris',
    );

    final error = await controller.editProduct(
      productId: product.id,
      name: product.name,
      priceText: '5000',
    );
    expect(error, isNull);

    final transaction = await (database.select(
      database.transactions,
    )..where((table) => table.id.equals(transactionId))).getSingle();
    final item = await (database.select(
      database.transactionItems,
    )..where((table) => table.transactionId.equals(transactionId))).getSingle();

    expect(transaction.totalAmount, 3500);
    expect(item.subtotal, 3500);
  });
}
