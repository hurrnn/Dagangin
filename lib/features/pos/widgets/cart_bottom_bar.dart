import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';

class CartBottomBar extends StatelessWidget {
  const CartBottomBar({
    required this.itemCount,
    required this.totalAmount,
    required this.onPay,
    super.key,
  });

  final int itemCount;
  final int totalAmount;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final enabled = itemCount > 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$itemCount item',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatRupiah(totalAmount),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: enabled ? onPay : null,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Bayar'),
            ),
          ],
        ),
      ),
    );
  }
}
