import 'package:flutter/foundation.dart';

import '../../../core/database/database.dart';
import '../data/stock_repository.dart';
import '../domain/stock_day.dart';

class StockController extends ChangeNotifier {
  StockController(AppDatabase database)
    : _repository = StockRepository(database) {
    day = _repository.watchDay(DateTime.now());
  }

  final StockRepository _repository;
  late final Stream<StockDay> day;
  final Set<int> _savingProducts = {};

  bool isSaving(int productId) => _savingProducts.contains(productId);

  Future<void> saveQuantityMade({
    required int productId,
    required DateTime day,
    required int quantity,
  }) async {
    if (_savingProducts.contains(productId)) {
      throw StateError('Stok varian sedang disimpan');
    }
    _savingProducts.add(productId);
    notifyListeners();
    try {
      await _repository.saveQuantityMade(
        productId: productId,
        day: day,
        quantity: quantity,
      );
    } finally {
      _savingProducts.remove(productId);
      notifyListeners();
    }
  }
}
