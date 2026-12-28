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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 140,
            ),
            itemCount: grouped[price]!.length,
            itemBuilder: (context, index) => ProductCard(
              product: grouped[price]![index],
              controller: controller,
            ),
          ),
        ],
      ],
    );
  }
}
