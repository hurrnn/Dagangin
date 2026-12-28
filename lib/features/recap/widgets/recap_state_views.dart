import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

class RecapLoadingView extends StatelessWidget {
  const RecapLoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class RecapErrorView extends StatelessWidget {
  const RecapErrorView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, color: AppColors.error, size: 40),
        SizedBox(height: 12),
        Text('Rekap gagal dimuat'),
      ],
    ),
  );
}

class RecapEmptyView extends StatelessWidget {
  const RecapEmptyView({required this.day, super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            color: AppColors.onSurfaceVariant,
            size: 48,
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada transaksi hari ini',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Hari ini: ${day.day}/${day.month}/${day.year}',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    ),
  );
}
