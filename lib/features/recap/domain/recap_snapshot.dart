import 'recap_models.dart';
import 'recap_period.dart';

class RecapSnapshot {
  const RecapSnapshot({
    required this.period,
    required this.range,
    required this.summary,
    required this.variants,
    required this.transactions,
    required this.dailyRevenue,
    required this.canGoNext,
  });

  final RecapPeriod period;
  final RecapPeriodRange range;
  final RecapSummary summary;
  final List<TopVariant> variants;
  final List<RecapTransaction> transactions;
  final List<RecapDayRevenue> dailyRevenue;
  final bool canGoNext;
}
