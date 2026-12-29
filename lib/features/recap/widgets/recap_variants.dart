import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/recap_models.dart';

class RecapVariants extends StatelessWidget {
  const RecapVariants({required this.variants, super.key});

  final List<TopVariant> variants;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Varian Terlaris',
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
            if (variants.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Belum ada varian terjual',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
              )
            else
              for (var index = 0; index < variants.length; index++)
                _VariantRow(
                  rank: index + 1,
                  variant: variants[index],
                  showDivider: index < variants.length - 1,
                ),
          ],
        ),
      ),
    ],
  );
}

class _VariantRow extends StatelessWidget {
  const _VariantRow({
    required this.rank,
    required this.variant,
    required this.showDivider,
  });

  final int rank;
  final TopVariant variant;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      border: showDivider
          ? const Border(bottom: BorderSide(color: AppColors.outlineVariant))
          : null,
    ),
    child: Row(
      children: [
        _RankBadge(rank: rank),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            variant.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          '${variant.piecesSold} pcs',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: rank == 1 ? AppColors.accentContainer : AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text('$rank', style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}
