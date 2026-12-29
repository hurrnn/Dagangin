import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controllers/pos_controller.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.controller,
    super.key,
  });

  final Product product;
  final PosController controller;

  @override
  Widget build(BuildContext context) {
    final quantity = controller.quantityFor(product.id);
    final selected = quantity > 0;
    final remaining = controller.remainingStockFor(product.id);
    final stockLabel = remaining == null
        ? null
        : remaining == 0
        ? 'Habis'
        : 'Sisa $remaining';
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return InkWell(
      onTap: () => controller.addProduct(product),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minHeight: 104),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: textScale > 1.3 ? 3 : 2,
                    overflow: textScale > 1.3 ? null : TextOverflow.ellipsis,
                  ),
                ),
                if (selected)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$quantity',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  formatRupiah(product.price),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                if (stockLabel != null)
                  Text(
                    stockLabel,
                    style: TextStyle(
                      color: remaining! < 0
                          ? AppColors.error
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                if (selected)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () => controller.removeProduct(product.id),
                      tooltip: 'Kurangi ${product.name}',
                      icon: const Icon(Icons.remove),
                      color: AppColors.onAccentContainer,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.accentContainer,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
