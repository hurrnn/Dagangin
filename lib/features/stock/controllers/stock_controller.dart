import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/database/database.dart';
import '../data/stock_repository.dart';
import '../domain/stock_day.dart';
import '../domain/stock_date_selection.dart';

class StockController extends ChangeNotifier {
  StockController(AppDatabase database)
    : _repository = StockRepository(database),
      _selectedDate = StockDateSelection.today.dateFrom(DateTime.now()) {
    day = _repository.watchDay(_selectedDate);
    _scheduleDateRefresh();
  }

  final StockRepository _repository;
  late Stream<StockDay> day;
  DateTime _selectedDate;
  Timer? _dateChangeTimer;
  StockDateSelection _selection = StockDateSelection.today;
  final Set<int> _savingProducts = {};

  StockDateSelection get selection => _selection;
  bool isSaving(int productId) => _savingProducts.contains(productId);

  void selectDate(StockDateSelection selection) {
    if (_selection == selection) return;
    _selection = selection;
    _selectedDate = selection.dateFrom(DateTime.now());
    day = _repository.watchDay(_selectedDate);
    _scheduleDateRefresh();
    notifyListeners();
  }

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

  Future<void> clearQuantityMade({
    required int productId,
    required DateTime day,
  }) async {
    if (_savingProducts.contains(productId)) {
      throw StateError('Stok varian sedang disimpan');
    }
    _savingProducts.add(productId);
    notifyListeners();
    try {
      await _repository.clearQuantityMade(productId: productId, day: day);
    } finally {
      _savingProducts.remove(productId);
      notifyListeners();
    }
  }

  void _scheduleDateRefresh() {
    _dateChangeTimer?.cancel();
    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    _dateChangeTimer = Timer(nextDay.difference(now), () {
      _selectedDate = _selection.dateFrom(DateTime.now());
      day = _repository.watchDay(_selectedDate);
      notifyListeners();
      _scheduleDateRefresh();
    });
  }

  @override
  void dispose() {
    _dateChangeTimer?.cancel();
    super.dispose();
  }
}
