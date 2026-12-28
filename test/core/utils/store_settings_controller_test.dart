import 'package:aplikasi_dagang/core/utils/store_settings_controller.dart';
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
}
