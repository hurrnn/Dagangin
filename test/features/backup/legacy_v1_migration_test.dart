import 'dart:io';

import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/core/utils/store_settings_controller.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/legacy_upgrade_expectations.dart';
import 'support/legacy_v1_database_fixture.dart';

void main() {
  test(
    'disk v1 database upgrades to v3 without losing data or recap dates',
    () async {
      final today = DateTime.now();
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      final file = await createLegacyV1DatabaseFile(today);
      addTearDown(() => file.parent.delete(recursive: true));

      SharedPreferences.setMockInitialValues({'store_name': 'Warung Lama'});
      expectLegacyV1Storage(file);
      await expectLegacyV1Totals(
        file,
        RecapPeriodRange.forPeriod(RecapPeriod.daily, yesterday),
        2,
        24500,
        6,
        13000,
        11500,
      );
      await expectLegacyV1Totals(
        file,
        RecapPeriodRange.forPeriod(RecapPeriod.daily, today),
        2,
        23500,
        6,
        8500,
        15000,
      );
      for (final period in [RecapPeriod.weekly, RecapPeriod.monthly]) {
        await expectLegacyV1Totals(
          file,
          RecapPeriodRange.forPeriod(period, today),
          4,
          48000,
          12,
          21500,
          26500,
        );
      }
      final database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final products = await database.select(database.products).get();
      final transactions = await database.select(database.transactions).get();
      final items = await database.select(database.transactionItems).get();
      final migratedVersion = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(migratedVersion.read<int>('user_version'), 3);
      expect(products, hasLength(7));
      expect(
        products
            .map((row) => '${row.id}:${row.name}:${row.price}:${row.isActive}')
            .toList(),
        [
          '1:Mayonnaise:4500:true',
          '2:Mentai:3500:true',
          '3:Bolognese:3500:true',
          '4:Coklat:3500:true',
          '5:Matcha:4000:true',
          '6:Double Cheese:4000:true',
          '7:Ayam Suwir Pedas:4000:false',
        ],
      );
      expect(transactions.map((row) => row.id), [101, 102, 103, 104]);
      expect(
        transactions
            .map(
              (row) =>
                  '${row.id}:${row.totalAmount}:${row.paidAmount}:'
                  '${row.changeAmount}:${row.paymentMethod}',
            )
            .toList(),
        [
          '101:13000:15000:2000:tunai',
          '102:11500:11500:0:qris',
          '103:8500:10000:1500:tunai',
          '104:15000:15000:0:qris',
        ],
      );
      expect(
        transactions.firstWhere((row) => row.id == 101).createdAt,
        DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 30),
      );
      expect(items, hasLength(8));
      expect(
        items.map(
          (row) =>
              '${row.id}:${row.transactionId}:${row.productId}:'
              '${row.quantity}:${row.subtotal}',
        ),
        [
          '1:101:1:2:9000',
          '2:101:7:1:4000',
          '3:102:2:1:3500',
          '4:102:5:2:8000',
          '5:103:1:1:4500',
          '6:103:7:1:4000',
          '7:104:2:3:10500',
          '8:104:1:1:4500',
        ],
      );

      final settings = StoreSettingsController(database: database);
      addTearDown(settings.dispose);
      await settings.load();
      expect(settings.storeName.value, 'Warung Lama');
      expect(await database.readStoreName(), 'Warung Lama');
      expect(
        (await SharedPreferences.getInstance()).getString('store_name'),
        'Warung Lama',
      );

      await expectAllMigratedRecaps(database, today, yesterday);
      await verifyMigratedStockAndCancellation(database, today);
    },
  );
}
