import 'package:aplikasi_dagang/core/database/database.dart';
import 'package:aplikasi_dagang/features/recap/data/recap_queries.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_period.dart';
import 'package:aplikasi_dagang/features/recap/domain/recap_snapshot.dart';
import 'package:aplikasi_dagang/features/recap/widgets/recap_content.dart';
import 'package:aplikasi_dagang/features/recap/widgets/recap_history.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'support/legacy_v1_database_fixture.dart';

void main() {
  testWidgets('Rekap content shows legacy records from the disk database', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final snapshots = await tester.runAsync(() async {
      final today = DateTime.now();
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      final file = await createLegacyV1DatabaseFile(today);
      final database = AppDatabase(NativeDatabase(file));
      try {
        await database.select(database.transactions).get();
        await initializeDateFormatting('id_ID');
        return (
          file,
          await _readSnapshot(database, today),
          await _readSnapshot(database, yesterday),
        );
      } finally {
        await database.close();
      }
    });
    expect(snapshots, isNotNull);
    final (file, today, yesterday) = snapshots!;
    addTearDown(() => file.parent.delete(recursive: true));

    await _pumpSnapshot(tester, today);
    expect(find.text('Rp 23.500'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RecapHistory),
        matching: find.text('Rp 8.500'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(RecapHistory),
        matching: find.text('Rp 15.000'),
      ),
      findsOneWidget,
    );

    await _pumpSnapshot(tester, yesterday);
    expect(find.text('Rp 24.500'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RecapHistory),
        matching: find.text('Rp 13.000'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(RecapHistory),
        matching: find.text('Rp 11.500'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<RecapSnapshot> _readSnapshot(
  AppDatabase database,
  DateTime anchor,
) async {
  final range = RecapPeriodRange.forPeriod(RecapPeriod.daily, anchor);
  return RecapSnapshot(
    period: RecapPeriod.daily,
    range: range,
    summary: await database.watchRecapSummary(range).first,
    variants: await database.watchTopVariants(range).first,
    transactions: await database.watchPeriodTransactions(range).first,
    dailyRevenue: await database.watchDailyRevenue(range).first,
    canGoNext: false,
  );
}

Future<void> _pumpSnapshot(WidgetTester tester, RecapSnapshot snapshot) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: RecapContent(
          snapshot: snapshot,
          onTransactionTap: (_) {},
          onPeriodChanged: (_) {},
          onPrevious: () {},
          onNext: () {},
        ),
      ),
    ),
  );
  await tester.pump();
}
