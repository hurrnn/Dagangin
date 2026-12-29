import 'package:aplikasi_dagang/core/utils/store_settings_controller.dart';
import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads default and saves trimmed store name', () async {
    final controller = StoreSettingsController();
    addTearDown(controller.dispose);

    await controller.load();
    expect(controller.storeName.value, 'Kasir Risol');

    expect(await controller.save('  Warung Bu Siti  '), isNull);
    expect(controller.storeName.value, 'Warung Bu Siti');

    final reloaded = StoreSettingsController();
    addTearDown(reloaded.dispose);
    await reloaded.load();
    expect(reloaded.storeName.value, 'Warung Bu Siti');
  });

  test('empty name shows friendly validation error', () async {
    final controller = StoreSettingsController();
    addTearDown(controller.dispose);
    await controller.load();

    final error = await controller.save('   ');

    expect(error, 'Nama usaha wajib diisi');
    expect(controller.storeName.value, 'Kasir Risol');
  });

  test(
    'copies legacy preference into Drift and reads imported name first',
    () async {
      SharedPreferences.setMockInitialValues({'store_name': 'Warung Lama'});
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final controller = StoreSettingsController(database: database);
      addTearDown(controller.dispose);

      await controller.load();
      expect(await database.readStoreName(), 'Warung Lama');
      await database.saveStoreName('Warung Cadangan');
      final reloaded = StoreSettingsController(database: database);
      addTearDown(reloaded.dispose);
      await reloaded.load();

      expect(reloaded.storeName.value, 'Warung Cadangan');
      expect(
        SharedPreferences.getInstance().then(
          (preferences) => preferences.getString('store_name'),
        ),
        completion('Warung Lama'),
      );
    },
  );
}
