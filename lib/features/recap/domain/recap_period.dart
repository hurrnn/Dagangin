enum RecapPeriod { daily, weekly, monthly }

class RecapPeriodRange {
  const RecapPeriodRange({required this.start, required this.end});

  factory RecapPeriodRange.forPeriod(RecapPeriod period, DateTime anchor) {
    final date = DateTime(anchor.year, anchor.month, anchor.day);
    final start = switch (period) {
      RecapPeriod.daily => date,
      RecapPeriod.weekly => DateTime(
        date.year,
        date.month,
        date.day - date.weekday + 1,
      ),
      RecapPeriod.monthly => DateTime(date.year, date.month),
    };
    final end = switch (period) {
      RecapPeriod.daily => start.add(const Duration(days: 1)),
      RecapPeriod.weekly => start.add(const Duration(days: 7)),
      RecapPeriod.monthly => DateTime(start.year, start.month + 1),
    };
    return RecapPeriodRange(start: start, end: end);
  }

  final DateTime start;
  final DateTime end;

  List<DateTime> get days => List.generate(
    end.difference(start).inDays,
    (index) => start.add(Duration(days: index)),
  );

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  bool canMoveForward(RecapPeriod period, DateTime now) =>
      start.isBefore(RecapPeriodRange.forPeriod(period, now).start);

  RecapPeriodRange move(RecapPeriod period, int offset) {
    final anchor = switch (period) {
      RecapPeriod.daily => start.add(Duration(days: offset)),
      RecapPeriod.weekly => start.add(Duration(days: 7 * offset)),
      RecapPeriod.monthly => DateTime(start.year, start.month + offset),
    };
    return RecapPeriodRange.forPeriod(period, anchor);
  }
}
