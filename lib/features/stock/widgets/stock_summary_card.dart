import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/stock_day.dart';

class StockSummaryCard extends StatelessWidget {
  const StockSummaryCard({required this.day, super.key});

  final StockDay day;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Column(
      children: [
        _SummaryRow(label: 'Total dibuat', quantity: day.totalMade),
        const SizedBox(height: 8),
        _SummaryRow(label: 'Total terjual', quantity: day.totalSold),
        const SizedBox(height: 8),
        _SummaryRow(label: 'Total sisa', quantity: day.totalRemaining),
      ],
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.quantity});

  final String label;
  final int quantity;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(color: AppColors.onSurfaceVariant),
        ),
      ),
      Text(
        '$quantity pcs',
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ],
  );
}
