import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/database/database.dart';
import '../../stock/data/stock_repository.dart';
import '../../stock/domain/stock_day.dart';

class PosStockTracker {
  PosStockTracker(
    AppDatabase database, {
    required this.onChanged,
    required this.onError,
  }) : _repository = StockRepository(database) {
    _trackedDate = _dateOnly(DateTime.now());
    _watchDate(_trackedDate);
    _scheduleDateRefresh();
  }

  final StockRepository _repository;
  final VoidCallback onChanged;
  final ValueChanged<Object> onError;
  StreamSubscription<StockDay>? _subscription;
  Timer? _dateChangeTimer;
  late DateTime _trackedDate;
  Map<int, StockVariantDay> _variants = {};
  String? _warning;

  void _watchDate(DateTime date) {
    _subscription = _repository.watchDay(date).listen(
      (day) {
        if (_trackedDate != date) return;
        _variants = {
          for (final variant in day.variants) variant.productId: variant,
        };
        onChanged();
      },
      onError: (Object error) {
        onError(error);
        onChanged();
      },
    );
  }

  void _scheduleDateRefresh() {
    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    _dateChangeTimer = Timer(nextDay.difference(now), () {
      final today = _dateOnly(DateTime.now());
      if (today != _trackedDate) {
        _trackedDate = today;
        _variants = {};
        unawaited(_subscription?.cancel());
        _watchDate(today);
        onChanged();
      }
      _scheduleDateRefresh();
    });
  }

  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  int? remainingFor(int productId) => _variants[productId]?.remaining;

  void checkQuantity(Product product, int current, int next) {
    final remaining = remainingFor(product.id);
    final crossesAvailableStock =
        remaining != null &&
        (current <= remaining || (current == 0 && remaining < 0)) &&
        next > remaining;
    _warning = crossesAvailableStock
        ? 'Pesanan ${product.name} melebihi sisa stok $remaining pcs. '
              'Pesanan tetap dapat dilanjutkan.'
        : null;
  }

  String? takeWarning() {
    final warning = _warning;
    _warning = null;
    return warning;
  }

  void dispose() {
    _dateChangeTimer?.cancel();
    unawaited(_subscription?.cancel());
  }
}
