import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'models.dart';
import 'tables.dart';

export 'models.dart';

part 'database.g.dart';
part 'product_queries.dart';
part 'transaction_queries.dart';

@DriftDatabase(
  tables: [
    Products,
    Transactions,
    TransactionItems,
    DailyStockEntries,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'aplikasi_dagang',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onCreate: (m) async {
      await m.createAll();
      await _seedProducts();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(dailyStockEntries);
      }
      if (from < 3) {
        await m.createTable(appSettings);
      }
    },
  );

  Future<String?> readStoreName() async {
    final setting = await (select(
      appSettings,
    )..where((row) => row.key.equals('store_name'))).getSingleOrNull();
    return setting?.value;
  }

  Future<void> saveStoreName(String name) async {
    await transaction(() async {
      await into(appSettings).insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: 'store_name', value: name),
      );
    });
  }

  Future<void> _seedProducts() async {
    await batch((batch) {
      batch.insertAll(products, [
        ProductsCompanion.insert(name: 'Mayonnaise', price: 3500),
        ProductsCompanion.insert(name: 'Mentai', price: 3500),
        ProductsCompanion.insert(name: 'Bolognese', price: 3500),
        ProductsCompanion.insert(name: 'Coklat', price: 3500),
        ProductsCompanion.insert(name: 'Matcha', price: 4000),
        ProductsCompanion.insert(name: 'Double Cheese', price: 4000),
        ProductsCompanion.insert(name: 'Ayam Suwir Pedas', price: 4000),
      ]);
    });
  }

  Future<int> saveTransaction({
    required List<CartItem> items,
    required String paymentMethod,
    int? paidAmount,
  }) async {
    if (items.isEmpty) {
      throw ArgumentError('Keranjang tidak boleh kosong');
    }

    final normalizedMethod = paymentMethod.toLowerCase();
    if (normalizedMethod != 'tunai' && normalizedMethod != 'qris') {
      throw ArgumentError('Metode pembayaran tidak valid');
    }

    final quantities = _normalizeItems(items);
    final productIds = quantities.keys.toList();

    return transaction(() async {
      final rows = await (select(
        products,
      )..where((p) => p.isActive.equals(true) & p.id.isIn(productIds))).get();
      final productById = <int, Product>{for (final row in rows) row.id: row};
      if (productById.length != productIds.length) {
        throw StateError('Ada produk yang tidak tersedia');
      }

      final totalAmount = quantities.entries.fold<int>(
        0,
        (sum, entry) => sum + (entry.value * productById[entry.key]!.price),
      );
      final int actualPaidAmount;
      if (normalizedMethod == 'qris') {
        actualPaidAmount = totalAmount;
      } else {
        if (paidAmount == null) {
          throw ArgumentError('Uang pembeli harus diisi');
        }
        actualPaidAmount = paidAmount;
      }
      final changeAmount = normalizedMethod == 'qris'
          ? 0
          : calculateChange(totalAmount, actualPaidAmount);

      final transactionId = await into(transactions).insert(
        TransactionsCompanion.insert(
          totalAmount: totalAmount,
          paidAmount: actualPaidAmount,
          changeAmount: changeAmount,
          paymentMethod: normalizedMethod,
        ),
      );

      await batch((batch) {
        for (final entry in quantities.entries) {
          batch.insert(
            transactionItems,
            TransactionItemsCompanion.insert(
              transactionId: transactionId,
              productId: entry.key,
              quantity: entry.value,
              subtotal: entry.value * productById[entry.key]!.price,
            ),
          );
        }
      });
      return transactionId;
    });
  }

  Map<int, int> _normalizeItems(List<CartItem> items) {
    final quantities = <int, int>{};
    for (final item in items) {
      if (item.quantity <= 0) {
        throw ArgumentError('Jumlah produk harus lebih dari nol');
      }
      quantities[item.productId] =
          (quantities[item.productId] ?? 0) + item.quantity;
    }
    return quantities;
  }
}
