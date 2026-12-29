import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upgrades version 1 without deleting existing records', () async {
    final executor = NativeDatabase.memory(
      setup: (database) {
        database.execute(
          'CREATE TABLE products ('
          'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
          'name TEXT NOT NULL, price INTEGER NOT NULL, '
          'is_active INTEGER NOT NULL DEFAULT 1)',
        );
        database.execute(
          'CREATE TABLE transactions ('
          'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
          'total_amount INTEGER NOT NULL, paid_amount INTEGER NOT NULL, '
          'change_amount INTEGER NOT NULL, payment_method TEXT NOT NULL, '
          'created_at INTEGER NOT NULL)',
        );
        database.execute(
          'CREATE TABLE transaction_items ('
          'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
          'transaction_id INTEGER NOT NULL REFERENCES transactions(id) '
          'ON DELETE CASCADE, product_id INTEGER NOT NULL REFERENCES products(id), '
          'quantity INTEGER NOT NULL, subtotal INTEGER NOT NULL)',
        );
        database.execute(
          "INSERT INTO products (id, name, price) "
          "VALUES (1, 'Mayonnaise', 3500)",
        );
        database.execute(
          "INSERT INTO transactions "
          "(id, total_amount, paid_amount, change_amount, payment_method, "
          'created_at) VALUES (9, 3500, 3500, 0, \'qris\', 1798531200)',
        );
        database.execute(
          'INSERT INTO transaction_items '
          '(id, transaction_id, product_id, quantity, subtotal) '
          'VALUES (11, 9, 1, 1, 3500)',
        );
        database.execute('PRAGMA user_version = 1');
      },
    );
    final database = AppDatabase(executor);
    addTearDown(database.close);
    expect(database.schemaVersion, 3);

    final product = await database.select(database.products).getSingle();
    final transaction = await database
        .select(database.transactions)
        .getSingle();
    final item = await database.select(database.transactionItems).getSingle();
    expect(product.name, 'Mayonnaise');
    expect(transaction.id, 9);
    expect(item.subtotal, 3500);
    expect(await database.readStoreName(), isNull);

    await database
        .into(database.dailyStockEntries)
        .insert(
          DailyStockEntriesCompanion.insert(
            productId: 1,
            stockDate: '2026-12-29',
            quantityMade: 8,
          ),
        );
    expect(
      await database
          .select(database.dailyStockEntries)
          .getSingle()
          .then((entry) => entry.quantityMade),
      8,
    );
  });
}
