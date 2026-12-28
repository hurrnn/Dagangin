import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/pos_controller.dart';
import 'payment_sheet_controls.dart';
import 'payment_sheet_content.dart';

Future<void> showPaymentSheet(BuildContext context, PosController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PaymentSheet(controller: controller),
  );
}

class PaymentSheet extends StatefulWidget {
  const PaymentSheet({required this.controller, super.key});

  final PosController controller;

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  final _paidController = TextEditingController();
  bool _saveInProgress = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
    _syncPaidAmount();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _paidController.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    _syncPaidAmount();
    if (!_saveInProgress &&
        widget.controller.cartItems.isEmpty &&
        Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _syncPaidAmount() {
    final nextText = widget.controller.paidAmount.toString();
    if (_paidController.text != nextText) {
      _paidController.text = nextText;
      _paidController.selection = TextSelection.collapsed(
        offset: nextText.length,
      );
    }
  }

  Future<void> _save() async {
    if (_saveInProgress || !widget.controller.canSave) {
      return;
    }
    setState(() => _saveInProgress = true);
    final result = await widget.controller.saveTransaction();
    if (!mounted) {
      return;
    }
    if (result != null) {
      Navigator.pop(context);
    } else {
      setState(() => _saveInProgress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 100),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .92,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: ListenableBuilder(
              listenable: widget.controller,
              builder: (context, _) => _SheetContent(
                controller: widget.controller,
                paidController: _paidController,
                isSaving: _saveInProgress,
                onSave: _save,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetContent extends StatelessWidget {
  const _SheetContent({
    required this.controller,
    required this.paidController,
    required this.isSaving,
    required this.onSave,
  });

  final PosController controller;
  final TextEditingController paidController;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (controller.errorMessage != null)
          ErrorBanner(message: controller.errorMessage!),
        SheetHeader(controller: controller),
        const SizedBox(height: 16),
        CartItems(controller: controller),
        const SizedBox(height: 16),
        TotalCard(totalAmount: controller.totalAmount),
        const SizedBox(height: 16),
        PaymentToggle(controller: controller),
        const SizedBox(height: 16),
        if (controller.paymentMethod == 'tunai') ...[
          CashControls(controller: controller, paidController: paidController),
          const SizedBox(height: 16),
          PaymentStatus(controller: controller),
        ] else
          const QrisInfo(),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: controller.canSave && !isSaving ? onSave : null,
          icon: isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_circle),
          label: const Text('Simpan Transaksi'),
        ),
      ],
    );
  }
}
