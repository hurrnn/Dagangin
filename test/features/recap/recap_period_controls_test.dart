import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:aplikasi_dagang/features/recap/widgets/recap_period_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('selects a period and disables forward navigation at today', (
    tester,
  ) async {
    RecapPeriod? selectedPeriod;
    var previousTaps = 0;
    var nextTaps = 0;
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 800),
              textScaler: TextScaler.linear(1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: RecapPeriodControls(
                period: RecapPeriod.daily,
                canGoNext: false,
                onPeriodChanged: (period) => selectedPeriod = period,
                onPrevious: () => previousTaps++,
                onNext: () => nextTaps++,
              ),
            ),
          ),
        ),
      ),
    );

    for (final label in ['Harian', 'Mingguan', 'Bulanan']) {
      final text = tester.widget<Text>(find.text(label));
      expect(text.maxLines, 1);
      expect(text.softWrap, isFalse);
    }
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Mingguan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sebelumnya'));

    expect(selectedPeriod, RecapPeriod.weekly);
    expect(previousTaps, 1);
    expect(nextTaps, 0);
    final nextButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Berikutnya'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(nextButton.onPressed, isNull);
  });
}
