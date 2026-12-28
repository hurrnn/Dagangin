import 'package:flutter/foundation.dart';

import '../../../core/database/database.dart';
import '../domain/menu_page_state.dart';

class MenuController extends ChangeNotifier {
  MenuController(this._database);

  final AppDatabase _database;
  final Set<int> _savingProductIds = {};
  bool _isFormSaving = false;

  Stream<MenuPageState> get stateStream =>
      _database.watchAllProducts().map(MenuPageState.fromProducts);
  bool get isFormSaving => _isFormSaving;
  bool isProductSaving(int productId) => _savingProductIds.contains(productId);

  int? parsePrice(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return null;
    final parsed = int.tryParse(normalized);
    return parsed != null && parsed > 0 ? parsed : null;
  }

  String? validateName(String name, {int? excludeProductId}) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      return 'Nama varian wajib diisi';
    }
    if (normalized.length < 2) {
      return 'Nama varian minimal 2 karakter';
    }
    return null;
  }

  Future<String?> addProduct({
    required String name,
    required String priceText,
  }) async {
    if (_isFormSaving) return 'Sedang menyimpan, tunggu sebentar';
    final validationError = await _validate(name, priceText);
    if (validationError != null) return validationError;
    _isFormSaving = true;
    notifyListeners();
    try {
      await _database.addProduct(
        name: name.trim(),
        price: parsePrice(priceText)!,
      );
      return null;
    } catch (_) {
      return 'Varian gagal ditambahkan. Periksa data lalu coba lagi.';
    } finally {
      _isFormSaving = false;
      notifyListeners();
    }
  }

  Future<String?> editProduct({
    required int productId,
    required String name,
    required String priceText,
  }) async {
    if (_isFormSaving) return 'Sedang menyimpan, tunggu sebentar';
    final validationError = await _validate(
      name,
      priceText,
      excludeProductId: productId,
    );
    if (validationError != null) return validationError;
    _isFormSaving = true;
    notifyListeners();
    try {
      await _database.editProduct(
        productId: productId,
        name: name.trim(),
        price: parsePrice(priceText)!,
      );
      return null;
    } catch (_) {
      return 'Perubahan gagal disimpan. Periksa data lalu coba lagi.';
    } finally {
      _isFormSaving = false;
      notifyListeners();
    }
  }

  Future<String?> toggleProduct(Product product) =>
      setProductActive(product: product, isActive: !product.isActive);

  Future<String?> setProductActive({
    required Product product,
    required bool isActive,
  }) async {
    if (_savingProductIds.contains(product.id)) {
      return 'Status varian sedang diperbarui';
    }
    _savingProductIds.add(product.id);
    notifyListeners();
    try {
      await _database.setProductActive(
        productId: product.id,
        isActive: isActive,
      );
      return null;
    } catch (_) {
      return 'Status varian gagal diperbarui. Coba lagi.';
    } finally {
      _savingProductIds.remove(product.id);
      notifyListeners();
    }
  }

  Future<String?> _validate(
    String name,
    String priceText, {
    int? excludeProductId,
  }) async {
    final nameError = validateName(name, excludeProductId: excludeProductId);
    if (nameError != null) return nameError;
    if (parsePrice(priceText) == null) {
      return 'Harga harus berupa bilangan bulat lebih dari nol';
    }
    final normalized = name.trim();
    if (await _database.isProductNameTaken(
      normalized,
      excludeProductId: excludeProductId,
    )) {
      return 'Nama varian sudah digunakan. Gunakan nama lain.';
    }
    return null;
  }
}
