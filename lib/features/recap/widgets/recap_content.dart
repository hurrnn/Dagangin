import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/recap_period.dart';
import '../domain/recap_snapshot.dart';
import 'recap_daily_revenue.dart';
import 'recap_history.dart';
import 'recap_payment_cards.dart';
import 'recap_period_controls.dart';
import 'recap_summary.dart';
import 'recap_variants.dart';

class RecapContent extends StatelessWidget {
  const RecapContent({
    required this.snapshot,
    required this.onTransactionTap,
    required this.onPeriodChanged,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final RecapSnapshot snapshot;
  final ValueChanged<int> onTransactionTap;
  final ValueChanged<RecapPeriod> onPeriodChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverAppBar(
        pinned: true,
        toolbarHeight:
            72 +
            ((MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0.0, 1.5) *
                48),
        backgroundColor: AppColors.surfaceCard,
        title: _HeaderTitle(period: snapshot.period, range: snapshot.range),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${snapshot.summary.transactionCount} Transaksi',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            RecapPeriodControls(
              period: snapshot.period,
              canGoNext: snapshot.canGoNext,
              onPeriodChanged: onPeriodChanged,
              onPrevious: onPrevious,
              onNext: onNext,
            ),
            const SizedBox(height: 12),
            RecapSummaryCard(summary: snapshot.summary),
            const SizedBox(height: 12),
            RecapPaymentCards(summary: snapshot.summary),
            if (snapshot.period != RecapPeriod.daily) ...[
              const SizedBox(height: 20),
              RecapDailyRevenue(days: snapshot.dailyRevenue),
            ],
            const SizedBox(height: 20),
            RecapVariants(variants: snapshot.variants),
            const SizedBox(height: 20),
            RecapHistory(
              transactions: snapshot.transactions,
              showDate: snapshot.period != RecapPeriod.daily,
              onTransactionTap: onTransactionTap,
            ),
          ]),
        ),
      ),
    ],
  );
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.period, required this.range});

  final RecapPeriod period;
  final RecapPeriodRange range;

  @override
  Widget build(BuildContext context) {
    final title = switch (period) {
      RecapPeriod.daily => 'Rekap Harian',
      RecapPeriod.weekly => 'Rekap Mingguan',
      RecapPeriod.monthly => 'Rekap Bulanan',
    };
    final dateLabel = switch (period) {
      RecapPeriod.daily => DateFormat(
        'EEEE, d MMMM y',
        'id_ID',
      ).format(range.start),
      RecapPeriod.weekly =>
        '${DateFormat('d MMM y', 'id_ID').format(range.start)} - '
            '${DateFormat('d MMM y', 'id_ID').format(range.end.subtract(const Duration(days: 1)))}',
      RecapPeriod.monthly => DateFormat('MMMM y', 'id_ID').format(range.start),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        Text(dateLabel, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
