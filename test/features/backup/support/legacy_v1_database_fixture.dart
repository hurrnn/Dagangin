import 'dart:io';

// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

Future<File> createLegacyV1DatabaseFile(DateTime today) async {
  final directory = await Directory.systemTemp.createTemp('dagangin-v1-');
  final file = File(
    '${directory.path}${Platform.pathSeparator}aplikasi_dagang.sqlite',
  );
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  final database = sqlite3.open(file.path);
  try {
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
      "created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP)))",
    );
    database.execute(
      'CREATE TABLE transaction_items ('
      'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      'transaction_id INTEGER NOT NULL REFERENCES transactions(id) '
      'ON DELETE CASCADE, product_id INTEGER NOT NULL REFERENCES products(id), '
      'quantity INTEGER NOT NULL, subtotal INTEGER NOT NULL)',
    );
    database.execute('PRAGMA foreign_keys = ON');
    for (final product in const [
      [1, 'Mayonnaise', 4500, 1],
      [2, 'Mentai', 3500, 1],
      [3, 'Bolognese', 3500, 1],
      [4, 'Coklat', 3500, 1],
      [5, 'Matcha', 4000, 1],
      [6, 'Double Cheese', 4000, 1],
      [7, 'Ayam Suwir Pedas', 4000, 0],
    ]) {
      database.execute(
        'INSERT INTO products (id, name, price, is_active) VALUES (?, ?, ?, ?)',
        product,
      );
    }
    void insertTransaction(
      int id,
      int total,
      int paid,
      int change,
      String method,
      DateTime createdAt,
    ) {
      database.execute(
        'INSERT INTO transactions '
        '(id, total_amount, paid_amount, change_amount, payment_method, '
        'created_at) VALUES (?, ?, ?, ?, ?, ?)',
        [id, total, paid, change, method, _unixSeconds(createdAt)],
      );
    }

    insertTransaction(101, 13000, 15000, 2000, 'tunai', _at(yesterday, 23, 30));
    insertTransaction(102, 11500, 11500, 0, 'qris', _at(yesterday, 12, 0));
    insertTransaction(103, 8500, 10000, 1500, 'tunai', _at(today, 8, 0));
    insertTransaction(104, 15000, 15000, 0, 'qris', _at(today, 10, 0));
    for (final item in const [
      [1, 101, 1, 2, 9000],
      [2, 101, 7, 1, 4000],
      [3, 102, 2, 1, 3500],
      [4, 102, 5, 2, 8000],
      [5, 103, 1, 1, 4500],
      [6, 103, 7, 1, 4000],
      [7, 104, 2, 3, 10500],
      [8, 104, 1, 1, 4500],
    ]) {
      database.execute(
        'INSERT INTO transaction_items '
        '(id, transaction_id, product_id, quantity, subtotal) '
        'VALUES (?, ?, ?, ?, ?)',
        item,
      );
    }
    database.execute('PRAGMA user_version = 1');
  } finally {
    database.close();
  }
  return file;
}

DateTime _at(DateTime day, int hour, int minute) =>
    DateTime(day.year, day.month, day.day, hour, minute);

int legacyUnixSeconds(DateTime value) => _unixSeconds(value);

int _unixSeconds(DateTime value) => value.millisecondsSinceEpoch ~/ 1000;
