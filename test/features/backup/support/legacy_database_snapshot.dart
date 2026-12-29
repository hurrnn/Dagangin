import 'package:aplikasi_dagang/core/database/database.dart';

Future<List<Object?>> legacyDatabaseSnapshot(AppDatabase database) async => [
  await database.select(database.products).get(),
  await database.select(database.transactions).get(),
  await database.select(database.transactionItems).get(),
  await database.select(database.dailyStockEntries).get(),
  await database.readStoreName(),
];
