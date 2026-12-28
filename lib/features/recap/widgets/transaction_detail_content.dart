import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';

class TransactionDetailContent extends StatelessWidget {
  const TransactionDetailContent({
    required this.detail,
    required this.isDeleting,
    required this.error,
    required this.onCancel,
    super.key,
  });

  final TransactionDetail detail;
  final bool isDeleting;
  final String? error;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetHandle(),
        const SizedBox(height: 16),
        Text(
          'Detail Transaksi',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        _Summary(detail: detail),
        const SizedBox(height: 16),
        for (final item in detail.items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.productName),
            subtitle: Text('${item.quantity} pcs'),
            trailing: Text(formatRupiah(item.subtotal)),
          ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(error!, style: const TextStyle(color: AppColors.error)),
        ],
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: isDeleting ? null : onCancel,
          child: Text(isDeleting ? 'Membatalkan...' : 'Batalkan Transaksi'),
        ),
      ],
    ),
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.detail});

  final TransactionDetail detail;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat(
      'dd/MM/yyyy HH:mm',
      'id_ID',
    ).format(detail.createdAt);
    final method = detail.paymentMethod == 'tunai' ? 'Tunai' : 'QRIS';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$time · $method'),
          const SizedBox(height: 8),
          Text('Total: ${formatRupiah(detail.totalAmount)}'),
          Text('Uang diterima: ${formatRupiah(detail.paidAmount)}'),
          Text('Kembalian: ${formatRupiah(detail.changeAmount)}'),
        ],
      ),
    );
  }
}
