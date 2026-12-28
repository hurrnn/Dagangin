import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';

class RecapSummaryCard extends StatelessWidget {
  const RecapSummaryCard({required this.summary, super.key});

  final DailyRecap summary;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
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
              const Text(
                'Total Omzet Hari Ini',
                style: TextStyle(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(summary.totalAmount),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.accentContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Terjual',
                style: TextStyle(color: AppColors.onAccentContainer),
              ),
              Text(
                '${summary.piecesSold} pcs',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.onAccentContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
