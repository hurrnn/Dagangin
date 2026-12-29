import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('weekly range starts Monday and crosses the year boundary', () {
    final range = RecapPeriodRange.forPeriod(
      RecapPeriod.weekly,
      DateTime(2026, 1, 1),
    );

    expect(range.start, DateTime(2025, 12, 29));
    expect(range.end, DateTime(2026, 1, 5));
    expect(range.days, hasLength(7));
    expect(range.contains(DateTime(2026, 1, 4, 23, 59)), isTrue);
    expect(range.contains(DateTime(2026, 1, 5)), isFalse);
  });

  test('monthly range includes every day of a leap February', () {
    final range = RecapPeriodRange.forPeriod(
      RecapPeriod.monthly,
      DateTime(2024, 2, 29),
    );

    expect(range.start, DateTime(2024, 2));
    expect(range.end, DateTime(2024, 3));
    expect(range.days, hasLength(29));
  });

  test('monthly navigation moves cleanly across calendar years', () {
    final december = RecapPeriodRange.forPeriod(
      RecapPeriod.monthly,
      DateTime(2025, 12, 15),
    );

    expect(december.move(RecapPeriod.monthly, 1).start, DateTime(2026, 1));
    expect(december.move(RecapPeriod.monthly, -1).start, DateTime(2025, 11));
  });
}
