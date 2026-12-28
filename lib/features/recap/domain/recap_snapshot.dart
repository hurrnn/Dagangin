import '../../../core/database/database.dart';

class RecapSnapshot {
  const RecapSnapshot({
    required this.day,
    required this.summary,
    required this.variants,
    required this.transactions,
  });

  final DateTime day;
  final DailyRecap summary;
  final List<TopVariant> variants;
  final List<RecapTransaction> transactions;
}
