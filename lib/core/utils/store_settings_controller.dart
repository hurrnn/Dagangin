import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoreSettingsController {
  StoreSettingsController({this._preferences});

  static const defaultStoreName = 'Kasir Risol';
  static const fallbackAppName = 'Dagangin';
  static const _storeNameKey = 'store_name';

  final ValueNotifier<String> storeName = ValueNotifier(defaultStoreName);
  bool hasSavedName = false;
  SharedPreferences? _preferences;

  Future<void> load() async {
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final savedName = preferences.getString(_storeNameKey)?.trim();
    hasSavedName = savedName?.isNotEmpty ?? false;
    storeName.value = savedName?.isEmpty ?? true
        ? defaultStoreName
        : savedName!;
  }

  Future<String?> save(String value) async {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return 'Nama usaha wajib diisi';
    }
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storeNameKey, normalized);
    if (!saved) {
      return 'Nama usaha gagal disimpan. Coba lagi.';
    }
    hasSavedName = true;
    storeName.value = normalized;
    return null;
  }

  void dispose() {
    storeName.dispose();
  }
}
