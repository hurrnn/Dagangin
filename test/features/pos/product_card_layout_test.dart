import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/pos/controllers/pos_controller.dart';
import 'package:aplikasi_dagang/features/pos/widgets/product_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('selected product cards fit at narrow width and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final products = [
      const Product(
        id: 1,
        name: 'Ayam Suwir Pedas Gurih',
        price: 4000,
        isActive: true,
      ),
      const Product(id: 2, name: 'Keju', price: 4000, isActive: true),
    ];
    final controller = _FakePosController(
      quantities: const {1: 2, 2: 1},
      remaining: const {1: 12, 2: 0},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: ProductSection(products: products, controller: controller),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Ayam Suwir Pedas Gurih'), findsOneWidget);
    expect(find.text('Rp 4.000'), findsWidgets);
    expect(find.text('Sisa 12'), findsOneWidget);
    expect(find.text('Habis'), findsOneWidget);
    expect(find.byTooltip('Kurangi Ayam Suwir Pedas Gurih'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });
}

class _FakePosController extends Fake implements PosController {
  _FakePosController({required this.quantities, required this.remaining});

  final Map<int, int> quantities;
  final Map<int, int?> remaining;

  @override
  int quantityFor(int productId) => quantities[productId] ?? 0;

  @override
  int? remainingStockFor(int productId) => remaining[productId];

  @override
  void addProduct(Product product) {}

  @override
  void removeProduct(int productId) {}
}
