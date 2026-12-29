import 'package:flutter/material.dart';

import '../domain/recap_period.dart';

class RecapPeriodControls extends StatelessWidget {
  const RecapPeriodControls({
    required this.period,
    required this.canGoNext,
    required this.onPeriodChanged,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final RecapPeriod period;
  final bool canGoNext;
  final ValueChanged<RecapPeriod> onPeriodChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SegmentedButton<RecapPeriod>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: RecapPeriod.daily,
            label: Text('Harian', maxLines: 1, softWrap: false),
          ),
          ButtonSegment(
            value: RecapPeriod.weekly,
            label: Text('Mingguan', maxLines: 1, softWrap: false),
          ),
          ButtonSegment(
            value: RecapPeriod.monthly,
            label: Text('Bulanan', maxLines: 1, softWrap: false),
          ),
        ],
        selected: {period},
        onSelectionChanged: (value) => onPeriodChanged(value.single),
      ),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
              label: const Text('Sebelumnya'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: canGoNext ? onNext : null,
              icon: const Icon(Icons.chevron_right),
              label: const Text('Berikutnya'),
            ),
          ),
        ],
      ),
    ],
  );
}
