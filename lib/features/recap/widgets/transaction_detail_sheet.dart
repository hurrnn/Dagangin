import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import 'transaction_detail_content.dart';

Future<bool?> showTransactionDetailSheet(
  BuildContext context,
  AppDatabase database,
  int transactionId,
) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      TransactionDetailSheet(database: database, transactionId: transactionId),
);

class TransactionDetailSheet extends StatefulWidget {
  const TransactionDetailSheet({
    required this.database,
    required this.transactionId,
    super.key,
  });

  final AppDatabase database;
  final int transactionId;

  @override
  State<TransactionDetailSheet> createState() => _TransactionDetailSheetState();
}

class _TransactionDetailSheetState extends State<TransactionDetailSheet> {
  late final Future<TransactionDetail> _detailFuture;
  bool _isDeleting = false;
  String? _deleteError;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.database.getTransactionDetail(widget.transactionId);
  }

  Future<void> _confirmCancellation() async {
    if (_isDeleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan transaksi?'),
        content: const Text('Omzet hari ini akan otomatis berkurang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _delete();
  }

  Future<void> _delete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _deleteError = null;
    });
    try {
      await widget.database.deleteTransaction(widget.transactionId);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _isDeleting = false;
          _deleteError = 'Transaksi gagal dibatalkan: $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedPadding(
    duration: const Duration(milliseconds: 150),
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .9,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: FutureBuilder<TransactionDetail>(
          future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Detail transaksi gagal dimuat'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return TransactionDetailContent(
              detail: snapshot.data!,
              isDeleting: _isDeleting,
              error: _deleteError,
              onCancel: _confirmCancellation,
            );
          },
        ),
      ),
    ),
  );
}
