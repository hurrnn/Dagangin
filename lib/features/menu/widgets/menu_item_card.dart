import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';

class MenuItemCard extends StatelessWidget {
  const MenuItemCard({
    required this.product,
    required this.isSaving,
    required this.onEdit,
    required this.onToggle,
    super.key,
  });

  final Product product;
  final bool isSaving;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final statusColor = product.isActive
        ? AppColors.success
        : AppColors.onSurfaceVariant;
    return Opacity(
      opacity: product.isActive ? 1 : 0.72,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(product.price),
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: product.isActive
                          ? AppColors.successContainer
                          : AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      product.isActive ? 'Tersedia' : 'Habis',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: 'Edit ${product.name}',
              child: IconButton(
                onPressed: isSaving ? null : onEdit,
                icon: const Icon(Icons.edit_outlined),
                iconSize: 24,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
            ),
            Switch(
              value: product.isActive,
              onChanged: isSaving ? null : onToggle,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.surfaceContainerHigh,
            ),
          ],
        ),
      ),
    );
  }
}
