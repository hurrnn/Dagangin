import 'dart:convert';
import 'dart:io';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/core/utils/store_settings_controller.dart';
import 'package:aplikasi_dagang/features/backup/data/backup_repository.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:aplikasi_dagang/features/stock/data/stock_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/legacy_recap_expectations.dart';
import 'support/legacy_database_snapshot.dart';
import 'support/legacy_v1_database_fixture.dart';

void main() {
  setUpAll(() {
    // The source and official target deliberately use different SQLite files.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test(
    'migrated disk backup imports atomically into an empty official DB',
    () async {
      final today = DateTime.now();
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      final legacyFile = await createLegacyV1DatabaseFile(today);
      final officialDirectory = await Directory.systemTemp.createTemp(
        'dagangin-resmi-',
      );
      addTearDown(() => legacyFile.parent.delete(recursive: true));
      addTearDown(() => officialDirectory.delete(recursive: true));
      SharedPreferences.setMockInitialValues({'store_name': 'Warung Lama'});

      final source = AppDatabase(NativeDatabase(legacyFile));
      addTearDown(source.close);
      await source.select(source.transactions).get();
      final settings = StoreSettingsController(database: source);
      addTearDown(settings.dispose);
      await settings.load();
      final stock = StockRepository(source);
      await stock.saveQuantityMade(productId: 1, day: today, quantity: 17);
      await stock.saveQuantityMade(productId: 7, day: yesterday, quantity: 9);
      final bytes = await BackupRepository(source).exportBackup();

      final officialFile = File(
        '${officialDirectory.path}${Platform.pathSeparator}aplikasi_dagang.sqlite',
      );
      final destination = AppDatabase(NativeDatabase(officialFile));
      addTearDown(destination.close);
      expect(await destination.select(destination.transactions).get(), isEmpty);
      expect(
        (await destination.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        3,
      );

      final corrupt = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      (corrupt['payload'] as Map<String, dynamic>)['storeName'] = 'Rusak';
      final untouchedProducts = await destination
          .select(destination.products)
          .get();
      await expectLater(
        BackupRepository(
          destination,
        ).importBackup(utf8.encode(jsonEncode(corrupt))),
        throwsFormatException,
      );
      expect(
        await destination.select(destination.products).get(),
        untouchedProducts,
      );
      expect(await destination.select(destination.transactions).get(), isEmpty);
      expect(await destination.readStoreName(), isNull);
      expect(
        await destination.select(destination.dailyStockEntries).get(),
        isEmpty,
      );

      expect(
        await BackupRepository(destination).importBackup(bytes),
        'Warung Lama',
      );
      expect(await destination.readStoreName(), 'Warung Lama');
      SharedPreferences.setMockInitialValues({
        'store_name': 'Nama Preferensi Lama',
      });
      final importedSettings = StoreSettingsController(database: destination);
      await importedSettings.load();
      expect(importedSettings.storeName.value, 'Warung Lama');
      expect(await destination.readStoreName(), 'Warung Lama');
      expect(
        (await SharedPreferences.getInstance()).getString('store_name'),
        'Nama Preferensi Lama',
      );
      importedSettings.dispose();
      expect(
        await destination.select(destination.products).get(),
        await source.select(source.products).get(),
      );
      expect(
        await destination.select(destination.transactions).get(),
        await source.select(source.transactions).get(),
      );
      expect(
        await destination.select(destination.transactionItems).get(),
        await source.select(source.transactionItems).get(),
      );
      expect(
        await destination.select(destination.dailyStockEntries).get(),
        await source.select(source.dailyStockEntries).get(),
      );
      await _expectAllRecaps(destination, today, yesterday);

      final beforeRejectedImport = await legacyDatabaseSnapshot(destination);
      await expectLater(
        BackupRepository(destination).importBackup(bytes),
        throwsStateError,
      );
      expect(await legacyDatabaseSnapshot(destination), beforeRejectedImport);
    },
  );
}

Future<void> _expectAllRecaps(
  AppDatabase database,
  DateTime today,
  DateTime yesterday,
) async {
  await _expectOneRecap(database, RecapPeriod.daily, yesterday, true);
  await _expectOneRecap(database, RecapPeriod.daily, today, false);
  final dailyRevenue = {
    legacyDateKey(yesterday): 24500,
    legacyDateKey(today): 23500,
  };
  await _expectOneRecap(
    database,
    RecapPeriod.weekly,
    today,
    false,
    dailyRevenue: dailyRevenue,
  );
  await _expectOneRecap(
    database,
    RecapPeriod.monthly,
    today,
    false,
    dailyRevenue: dailyRevenue,
  );
}

Future<void> _expectOneRecap(
  AppDatabase database,
  RecapPeriod period,
  DateTime anchor,
  bool yesterday, {
  Map<String, int> dailyRevenue = const {},
}) async {
  final daily = period == RecapPeriod.daily;
  await expectMigratedRecap(
    database: database,
    period: period,
    anchor: anchor,
    transactionIds: yesterday
        ? [101, 102]
        : daily
        ? [103, 104]
        : [101, 102, 103, 104],
    amount: yesterday
        ? 24500
        : daily
        ? 23500
        : 48000,
    pieces: daily ? 6 : 12,
    cash: yesterday
        ? 13000
        : daily
        ? 8500
        : 21500,
    qris: yesterday
        ? 11500
        : daily
        ? 15000
        : 26500,
    topVariants: yesterday
        ? ['Matcha:2', 'Mayonnaise:2', 'Ayam Suwir Pedas:1']
        : daily
        ? ['Mentai:3', 'Mayonnaise:2', 'Ayam Suwir Pedas:1']
        : ['Mayonnaise:4', 'Mentai:4', 'Ayam Suwir Pedas:2'],
    dailyRevenue: dailyRevenue,
  );
}
