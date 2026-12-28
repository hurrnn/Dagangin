import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controllers/pos_controller.dart';

class PaymentToggle extends StatelessWidget {
  const PaymentToggle({required this.controller, super.key});

  final PosController controller;

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
    segments: const [
      ButtonSegment(value: 'tunai', label: Text('Tunai')),
      ButtonSegment(value: 'qris', label: Text('QRIS')),
    ],
    selected: {controller.paymentMethod},
    onSelectionChanged: (value) => controller.setPaymentMethod(value.single),
  );
}

class CashControls extends StatelessWidget {
  const CashControls({
    required this.controller,
    required this.paidController,
    super.key,
  });

  final PosController controller;
  final TextEditingController paidController;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisExtent: 52,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (final amount in quickCashAmounts)
            OutlinedButton(
              onPressed: () => controller.addQuickCash(amount),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatRupiah(amount).replaceFirst('Rp ', ''),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          OutlinedButton(
            onPressed: controller.setExactCash,
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Uang Pas', maxLines: 1, softWrap: false),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        controller: paidController,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: 'Uang Diterima',
          prefixText: 'Rp ',
          suffixIcon: IconButton(
            onPressed: controller.resetPaidAmount,
            tooltip: 'Reset uang diterima',
            icon: Icon(Icons.close),
            constraints: BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ),
        onChanged: (value) =>
            controller.setPaidAmount(int.tryParse(value) ?? 0),
      ),
    ],
  );
}

class PaymentStatus extends StatelessWidget {
  const PaymentStatus({required this.controller, super.key});

  final PosController controller;

  @override
  Widget build(BuildContext context) {
    final enough = controller.isPaymentEnough;
    final color = enough ? AppColors.success : AppColors.error;
    final background = enough
        ? AppColors.successContainer
        : AppColors.errorContainer;
    final label = enough ? 'Kembalian' : 'Uang Kurang';
    final amount = enough ? controller.changeAmount : controller.shortAmount;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(label),
          Text(
            formatRupiah(amount),
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class QrisInfo extends StatelessWidget {
  const QrisInfo({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: const Column(
      children: [
        Icon(Icons.qr_code_2, size: 36),
        SizedBox(height: 8),
        Text('Pembayaran QRIS Statis'),
        Text('Pastikan pelanggan sudah scan nominal yang sesuai.'),
      ],
    ),
  );
}
