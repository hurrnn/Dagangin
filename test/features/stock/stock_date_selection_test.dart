import 'package:aplikasi_dagang/features/stock/domain/stock_date_selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provides matching display labels and page titles', () {
    expect(StockDateSelection.today.label, 'Hari ini');
    expect(StockDateSelection.today.pageTitle, 'Stok Hari ini');
    expect(StockDateSelection.tomorrow.label, 'Besok');
    expect(StockDateSelection.tomorrow.pageTitle, 'Stok Besok');
  });

  test('tomorrow selection rolls over month and year boundaries', () {
    expect(
      StockDateSelection.tomorrow.dateFrom(DateTime(2026, 1, 31)),
      DateTime(2026, 2, 1),
    );
    expect(
      StockDateSelection.tomorrow.dateFrom(DateTime(2026, 12, 31)),
      DateTime(2027, 1, 1),
    );
  });

  test('today selection normalizes the time', () {
    expect(
      StockDateSelection.today.dateFrom(DateTime(2026, 12, 30, 23, 59)),
      DateTime(2026, 12, 30),
    );
  });
}
