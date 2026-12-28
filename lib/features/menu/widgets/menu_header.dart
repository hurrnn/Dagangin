import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/menu_page_state.dart';

class MenuHeader extends StatelessWidget {
  const MenuHeader({required this.state, super.key});

  final MenuPageState state;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Kelola Menu',
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(
        '${state.availableCount} tersedia · ${state.unavailableCount} habis',
        style: const TextStyle(color: AppColors.onSurfaceVariant),
      ),
      if (state.allUnavailable) ...[
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Semua menu sedang Habis. Halaman Kasir akan kosong.',
            style: TextStyle(color: AppColors.onErrorContainer),
          ),
        ),
      ],
    ],
  );
}
