import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';

class StoreSettingsController {
  StoreSettingsController({this._preferences, this._database});

  static const defaultStoreName = 'Kasir Risol';
  static const fallbackAppName = 'Dagangin';
  static const _storeNameKey = 'store_name';

  final ValueNotifier<String> storeName = ValueNotifier(defaultStoreName);
  bool hasSavedName = false;
  SharedPreferences? _preferences;
  final AppDatabase? _database;

  Future<void> load() async {
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final preferenceName = preferences.getString(_storeNameKey)?.trim();
    var savedName = await _database?.readStoreName();
    if (savedName == null &&
        preferenceName != null &&
        preferenceName.isNotEmpty) {
      savedName = preferenceName;
      final database = _database;
      if (database != null) await database.saveStoreName(preferenceName);
    }
    hasSavedName = savedName?.isNotEmpty ?? false;
    storeName.value = hasSavedName ? savedName! : defaultStoreName;
  }

  Future<String?> save(String value) async {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return 'Nama usaha wajib diisi';
    }
    await _database?.saveStoreName(normalized);
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storeNameKey, normalized);
    hasSavedName = true;
    storeName.value = normalized;
    if (!saved) {
      return _database == null
          ? 'Nama usaha gagal disimpan. Coba lagi.'
          : 'Nama usaha tersimpan, tetapi preferensi lama gagal diperbarui.';
    }
    return null;
  }

  void applyImportedName(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      throw ArgumentError('Nama usaha pada cadangan tidak valid');
    }
    hasSavedName = true;
    storeName.value = normalized;
  }

  void dispose() {
    storeName.dispose();
  }
}
