import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/recap_models.dart';

class RecapHistory extends StatelessWidget {
  const RecapHistory({
    required this.transactions,
    required this.onTransactionTap,
    required this.showDate,
    super.key,
  });

  final List<RecapTransaction> transactions;
  final ValueChanged<int> onTransactionTap;
  final bool showDate;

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
            if (transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Belum ada transaksi pada periode ini',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
              )
            else
              for (var index = 0; index < transactions.length; index++)
                _HistoryRow(
                  transaction: transactions[index],
                  showDate: showDate,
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
    required this.showDate,
    required this.showDivider,
    required this.onTap,
  });

  final RecapTransaction transaction;
  final bool showDate;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCash = transaction.paymentMethod == 'tunai';
    final dateFormat = DateFormat(showDate ? 'd MMM, HH:mm' : 'HH:mm', 'id_ID');
    final time = dateFormat.format(transaction.createdAt);
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final paymentMethod = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isCash ? AppColors.successContainer : AppColors.accentContainer,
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
    );
    final amount = Text(
      formatRupiah(transaction.totalAmount),
      style: const TextStyle(fontWeight: FontWeight.w700),
    );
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
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    time,
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [paymentMethod, amount],
                  ),
                ],
              )
            : Row(
                children: [
                  Text(
                    time,
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(width: 12),
                  paymentMethod,
                  const Spacer(),
                  amount,
                ],
              ),
      ),
    );
  }
}
