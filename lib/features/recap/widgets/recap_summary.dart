import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/recap_models.dart';

class RecapSummaryCard extends StatelessWidget {
  const RecapSummaryCard({required this.summary, super.key});

  final RecapSummary summary;

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _total(context),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: _pieces(context),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(child: _total(context)),
                _pieces(context),
              ],
            ),
    );
  }

  Widget _total(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Total Omzet',
        style: TextStyle(color: AppColors.onSurfaceVariant),
      ),
      const SizedBox(height: 4),
      Text(
        formatRupiah(summary.totalAmount),
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    ],
  );

  Widget _pieces(BuildContext context) => Container(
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
  );
}
