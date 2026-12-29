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
    _subscription = _repository
        .watchDay(DateTime.now())
        .listen(
          (day) {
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

  final StockRepository _repository;
  final VoidCallback onChanged;
  final ValueChanged<Object> onError;
  StreamSubscription<StockDay>? _subscription;
  Map<int, StockVariantDay> _variants = {};
  String? _warning;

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
    unawaited(_subscription?.cancel());
  }
}
