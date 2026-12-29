import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/recap_models.dart';

class RecapDailyRevenue extends StatelessWidget {
  const RecapDailyRevenue({required this.days, super.key});

  final List<RecapDayRevenue> days;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Omzet per Hari',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          children: [
            for (var index = 0; index < days.length; index++)
              _DailyRevenueRow(
                revenue: days[index],
                showDivider: index < days.length - 1,
              ),
          ],
        ),
      ),
    ],
  );
}

class _DailyRevenueRow extends StatelessWidget {
  const _DailyRevenueRow({required this.revenue, required this.showDivider});

  final RecapDayRevenue revenue;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: showDivider
          ? const Border(bottom: BorderSide(color: AppColors.outlineVariant))
          : null,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('EEE, d MMM', 'id_ID').format(revenue.day),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              formatRupiah(revenue.amount),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: revenue.barFraction,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
