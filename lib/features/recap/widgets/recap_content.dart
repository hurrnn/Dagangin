import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/recap_snapshot.dart';
import 'recap_history.dart';
import 'recap_payment_cards.dart';
import 'recap_summary.dart';
import 'recap_variants.dart';

class RecapContent extends StatelessWidget {
  const RecapContent({
    required this.snapshot,
    required this.onTransactionTap,
    super.key,
  });

  final RecapSnapshot snapshot;
  final ValueChanged<int> onTransactionTap;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverAppBar(
        pinned: true,
        toolbarHeight: 72,
        backgroundColor: AppColors.surfaceCard,
        title: _HeaderTitle(day: snapshot.day),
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
            RecapSummaryCard(summary: snapshot.summary),
            const SizedBox(height: 12),
            RecapPaymentCards(summary: snapshot.summary),
            const SizedBox(height: 20),
            RecapVariants(variants: snapshot.variants),
            const SizedBox(height: 20),
            RecapHistory(
              transactions: snapshot.transactions,
              onTransactionTap: onTransactionTap,
            ),
          ]),
        ),
      ),
    ],
  );
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEEE, d MMMM y', 'id_ID').format(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Rekap Harian', style: Theme.of(context).textTheme.headlineSmall),
        Text(dateLabel, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
