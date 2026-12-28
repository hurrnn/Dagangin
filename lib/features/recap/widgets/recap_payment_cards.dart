import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';

class RecapPaymentCards extends StatelessWidget {
  const RecapPaymentCards({required this.summary, super.key});

  final DailyRecap summary;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _PaymentCard(
          label: 'Tunai',
          amount: summary.cashAmount,
          count: summary.cashCount,
          icon: Icons.payments_outlined,
          color: AppColors.success,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _PaymentCard(
          label: 'QRIS',
          amount: summary.qrisAmount,
          count: summary.qrisCount,
          icon: Icons.qr_code_2,
          color: AppColors.primary,
        ),
      ),
    ],
  );
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.label,
    required this.amount,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int amount;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
            Icon(icon, size: 20, color: color),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          formatRupiah(amount),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          '$count transaksi',
          style: const TextStyle(color: AppColors.onSurfaceVariant),
        ),
      ],
    ),
  );
}
