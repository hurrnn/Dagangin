import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controllers/pos_controller.dart';
import 'product_card.dart';

class ProductSection extends StatelessWidget {
  const ProductSection({
    required this.products,
    required this.controller,
    super.key,
  });

  final List<Product> products;
  final PosController controller;

  @override
  Widget build(BuildContext context) {
    final grouped = <int, List<Product>>{};
    for (final product in products) {
      grouped.putIfAbsent(product.price, () => []).add(product);
    }
    final prices = grouped.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final price in prices) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  formatRupiah(price),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${grouped[price]!.length} varian',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: _cardHeight(
                  context,
                  grouped[price]!,
                  constraints.maxWidth,
                ),
              ),
              itemCount: grouped[price]!.length,
              itemBuilder: (context, index) => ProductCard(
                product: grouped[price]![index],
                controller: controller,
              ),
            ),
          ),
        ],
      ],
    );
  }

  double _cardHeight(
    BuildContext context,
    List<Product> products,
    double gridWidth,
  ) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final textScale = textScaler.scale(1);
    final contentWidth = (gridWidth - 12) / 2 - 36;
    final titleLines = textScale > 1.3 ? 3 : 2;
    var requiredHeight = 164.0;
    for (final product in products) {
      final quantity = controller.quantityFor(product.id);
      final selected = quantity > 0;
      final remaining = controller.remainingStockFor(product.id);
      final stockLabel = remaining == null
          ? null
          : remaining == 0
          ? 'Habis'
          : 'Sisa $remaining';
      final badgeStyle = theme.textTheme.labelMedium?.copyWith(
        color: AppColors.onPrimary,
      );
      final badgeWidth = selected
          ? _textWidth('$quantity', badgeStyle, context) + 16
          : 0.0;
      final nameHeight = _textHeight(
        product.name,
        theme.textTheme.titleMedium,
        contentWidth - badgeWidth,
        titleLines,
        context,
      );
      final badgeHeight = selected
          ? _textHeight('$quantity', badgeStyle, contentWidth, 1, context) + 4
          : 0.0;
      final bodyStyle = theme.textTheme.bodyMedium;
      final footerHeight =
          _textHeight(
            formatRupiah(product.price),
            bodyStyle,
            contentWidth,
            null,
            context,
          ) +
          (stockLabel == null
              ? 0
              : _textHeight(
                  stockLabel,
                  bodyStyle,
                  contentWidth,
                  null,
                  context,
                )) +
          (selected ? 48 : 0);
      final height =
          math.max(nameHeight, badgeHeight) +
          8 +
          footerHeight +
          32 +
          (selected ? 4 : 2);
      requiredHeight = math.max(requiredHeight, height);
    }
    return requiredHeight;
  }

  double _textHeight(
    String text,
    TextStyle? style,
    double maxWidth,
    int? maxLines,
    BuildContext context,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
    )..layout(maxWidth: math.max(1, maxWidth));
    return painter.height;
  }

  double _textWidth(String text, TextStyle? style, BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return painter.width;
  }
}
