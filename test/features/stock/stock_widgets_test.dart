import 'package:aplikasi_dagang/features/stock/domain/stock_day.dart';
import 'package:aplikasi_dagang/features/stock/widgets/stock_summary_card.dart';
import 'package:aplikasi_dagang/features/stock/widgets/stock_variant_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('stock cards fit at 320px with enlarged text', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final day = StockDay(
      date: DateTime(2026, 12, 29),
      variants: const [
        StockVariantDay(
          productId: 7,
          productName: 'Ayam Suwir Pedas',
          quantityMade: 10,
          quantitySold: 8,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 800),
            textScaler: TextScaler.linear(1.5),
          ),
          child: Scaffold(
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  StockSummaryCard(day: day),
                  StockVariantCard(
                    variant: day.variants.single,
                    isSaving: false,
                    saveLabel: 'Hari ini',
                    onSave: (_) {},
                    onClear: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Habis'), findsNothing);
    expect(find.textContaining('Sisa 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clear action is available for filled stock', (tester) async {
    var cleared = false;
    const variant = StockVariantDay(
      productId: 7,
      productName: 'Ayam Suwir Pedas',
      quantityMade: 10,
      quantitySold: 8,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StockVariantCard(
            variant: variant,
            isSaving: false,
            saveLabel: 'Besok',
            onSave: (_) {},
            onClear: () => cleared = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Kosongkan stok Ayam Suwir Pedas'));
    expect(cleared, isTrue);
  });
}
