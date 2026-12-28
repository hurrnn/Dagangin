import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';

class RecapHistory extends StatelessWidget {
  const RecapHistory({
    required this.transactions,
    required this.onTransactionTap,
    super.key,
  });

  final List<RecapTransaction> transactions;
  final ValueChanged<int> onTransactionTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Riwayat Transaksi',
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
            for (var index = 0; index < transactions.length; index++)
              _HistoryRow(
                transaction: transactions[index],
                showDivider: index < transactions.length - 1,
                onTap: () => onTransactionTap(transactions[index].id),
              ),
          ],
        ),
      ),
    ],
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.transaction,
    required this.showDivider,
    required this.onTap,
  });

  final RecapTransaction transaction;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCash = transaction.paymentMethod == 'tunai';
    final time = DateFormat('HH:mm', 'id_ID').format(transaction.createdAt);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(
                  bottom: BorderSide(color: AppColors.outlineVariant),
                )
              : null,
        ),
        child: Row(
          children: [
            Text(
              time,
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isCash
                    ? AppColors.successContainer
                    : AppColors.accentContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isCash ? 'Tunai' : 'QRIS',
                style: TextStyle(
                  color: isCash
                      ? AppColors.onSuccessContainer
                      : AppColors.onAccentContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            Text(
              formatRupiah(transaction.totalAmount),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
