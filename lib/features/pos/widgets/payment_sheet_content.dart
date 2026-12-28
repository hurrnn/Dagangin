import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controllers/pos_controller.dart';

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.errorContainer,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.error),
    ),
    child: Text(
      message,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: AppColors.onErrorContainer),
    ),
  );
}

class SheetHeader extends StatelessWidget {
  const SheetHeader({required this.controller, super.key});

  final PosController controller;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pembayaran',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '${controller.totalItems} item',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close),
      ),
    ],
  );
}

class CartItems extends StatelessWidget {
  const CartItems({required this.controller, super.key});

  final PosController controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final line in controller.cartItems)
        Row(
          children: [
            Expanded(child: Text(line.product.name)),
            IconButton(
              onPressed: () => controller.removeProduct(line.product.id),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('${line.quantity}'),
            IconButton(
              onPressed: () => controller.addProduct(line.product),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: controller.clearCart,
          child: const Text('Kosongkan'),
        ),
      ),
    ],
  );
}

class TotalCard extends StatelessWidget {
  const TotalCard({required this.totalAmount, super.key});

  final int totalAmount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Total Tagihan'),
        Text(
          formatRupiah(totalAmount),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    ),
  );
}
