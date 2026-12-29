import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/recap_models.dart';

class RecapPaymentCards extends StatelessWidget {
  const RecapPaymentCards({required this.summary, super.key});

  final RecapSummary summary;

  @override
  Widget build(BuildContext context) {
    final cash = _PaymentCard(
      label: 'Tunai',
      amount: summary.cashAmount,
      count: summary.cashCount,
      icon: Icons.payments_outlined,
      color: AppColors.success,
    );
    final qris = _PaymentCard(
      label: 'QRIS',
      amount: summary.qrisAmount,
      count: summary.qrisCount,
      icon: Icons.qr_code_2,
      color: AppColors.primary,
    );
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [cash, const SizedBox(height: 12), qris],
          )
        : Row(
            children: [
              Expanded(child: cash),
              const SizedBox(width: 12),
              Expanded(child: qris),
            ],
          );
  }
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
