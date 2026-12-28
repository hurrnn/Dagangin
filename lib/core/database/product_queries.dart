part of 'database.dart';

extension AppDatabaseProductQueries on AppDatabase {
  Stream<List<Product>> watchAllProducts() =>
      (select(products)..orderBy([
            (table) => OrderingTerm(expression: table.price),
            (table) =>
                OrderingTerm(expression: table.name.collate(Collate.noCase)),
          ]))
          .watch();

  Stream<List<Product>> watchActiveProducts() =>
      (select(products)
            ..where((table) => table.isActive.equals(true))
            ..orderBy([
              (table) => OrderingTerm(expression: table.price),
              (table) =>
                  OrderingTerm(expression: table.name.collate(Collate.noCase)),
            ]))
          .watch();

  Future<int> addProduct({required String name, required int price}) async {
    final normalizedName = name.trim();
    _validateProduct(normalizedName, price);
    if (await isProductNameTaken(normalizedName)) {
      throw StateError('Nama varian sudah digunakan');
    }
    return into(
      products,
    ).insert(ProductsCompanion.insert(name: normalizedName, price: price));
  }

  Future<void> editProduct({
    required int productId,
    required String name,
    required int price,
  }) async {
    final normalizedName = name.trim();
    _validateProduct(normalizedName, price);
    if (await isProductNameTaken(normalizedName, excludeProductId: productId)) {
      throw StateError('Nama varian sudah digunakan');
    }
    final updated =
        await (update(
          products,
        )..where((table) => table.id.equals(productId))).write(
          ProductsCompanion(name: Value(normalizedName), price: Value(price)),
        );
    if (updated == 0) {
      throw StateError('Varian tidak ditemukan');
    }
  }

  Future<void> setProductActive({
    required int productId,
    required bool isActive,
  }) async {
    final updated =
        await (update(products)..where((table) => table.id.equals(productId)))
            .write(ProductsCompanion(isActive: Value(isActive)));
    if (updated == 0) {
      throw StateError('Varian tidak ditemukan');
    }
  }

  Future<void> softDeleteProduct(int productId) =>
      setProductActive(productId: productId, isActive: false);

  Future<bool> isProductNameTaken(String name, {int? excludeProductId}) async {
    final normalizedName = name.trim().toLowerCase();
    final query = select(products)
      ..where((table) => table.name.trim().lower().equals(normalizedName));
    if (excludeProductId != null) {
      query.where((table) => table.id.equals(excludeProductId).not());
    }
    return (await query.get()).isNotEmpty;
  }

  void _validateProduct(String name, int price) {
    if (name.isEmpty) {
      throw ArgumentError('Nama varian wajib diisi');
    }
    if (price <= 0) {
      throw ArgumentError('Harga harus lebih dari nol');
    }
  }
}
