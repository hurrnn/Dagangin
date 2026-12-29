import 'package:drift/drift.dart';

@DataClassName('Product')
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  IntColumn get price => integer()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

@DataClassName('TransactionRecord')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get totalAmount => integer()();

  IntColumn get paidAmount => integer()();

  IntColumn get changeAmount => integer()();

  TextColumn get paymentMethod => text()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('TransactionItemRecord')
class TransactionItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get transactionId =>
      integer().references(Transactions, #id, onDelete: KeyAction.cascade)();

  IntColumn get productId => integer().references(Products, #id)();

  IntColumn get quantity => integer()();

  IntColumn get subtotal => integer()();
}

@DataClassName('DailyStockEntry')
class DailyStockEntries extends Table {
  IntColumn get productId => integer().references(Products, #id)();

  TextColumn get stockDate => text()();

  IntColumn get quantityMade => integer()();

  @override
  Set<Column> get primaryKey => {productId, stockDate};
}

class AppSettings extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
