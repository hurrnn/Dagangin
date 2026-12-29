import 'package:aplikasi_dagang/core/widgets/startup_failure_app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('startup database errors are shown instead of a blank screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const StartupFailureApp(error: 'migration failed: disk is read-only'),
    );

    expect(
      find.text('Data lokal gagal dibuka atau dimigrasikan.'),
      findsOneWidget,
    );
    expect(find.text('migration failed: disk is read-only'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
