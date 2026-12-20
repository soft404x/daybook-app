import 'dart:ui' show SemanticsAction;

import 'package:daybook/app/di/services.dart';
import 'package:daybook/core/db/database.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/main.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> run(
    WidgetTester tester,
    Future<void> Function(GoRouter router) check, {
    bool large = false,
  }) async {
    final semantics = tester.ensureSemantics();
    final services = GetIt.asNewInstance();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = large
        ? const Size(320, 600)
        : const Size(390, 844);
    tester.platformDispatcher.textScaleFactorTestValue = large ? 2 : 1;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    configureServices(
      services,
      database: DaybookDatabase(NativeDatabase.memory()),
    );
    final router = services<GoRouter>();
    try {
      await services<JournalRepository>().save(
        title: 'Morning walk',
        body: 'Sunny day',
        color: NoteColor.pink,
      );
      await tester.pumpWidget(MainApp(router: router));
      await tester.pumpAndSettle();
      await check(router);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await services.reset();
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
      semantics.dispose();
    }
  }

  testWidgets('actionable calendar dates support screen reader taps', (
    tester,
  ) async {
    await run(tester, (router) async {
      router.go('/calendar');
      await tester.pumpAndSettle();
      final now = DateTime.now();
      final date = DateTime(now.year, now.month, now.day == 1 ? 2 : 1);
      final target = find.semantics.byLabel(
        DateFormat.yMMMMEEEEd('en').format(date),
      );
      expect(target, findsOneWidget);
      expect(
        target.evaluate().single.getSemanticsData().hasAction(
          SemanticsAction.tap,
        ),
        isTrue,
      );
      tester.semantics.tap(target);
      await tester.pumpAndSettle();
      expect(find.text('No entries for this day.'), findsOneWidget);
    });
  });
  for (final path in [
    '/journal',
    '/write',
    '/settings',
    '/reflect',
    '/calendar',
    '/collections',
    '/insights',
    '/entry/1',
  ]) {
    testWidgets('controls have labels and adequate touch areas on $path', (
      tester,
    ) async {
      await run(tester, (router) async {
        router.go(path);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    });
  }
  testWidgets(
    'dark mode at 200% supports detail, empty filters and retry states',
    (tester) async {
      await run(tester, (router) async {
        await tester.ensureVisible(find.text('Moods'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Moods'));
        await tester.pumpAndSettle();
        expect(find.text('No mood recorded yet'), findsOneWidget);
        expect(find.text('New entry'), findsOneWidget);
        for (final route in [
          '/entry/1',
          '/entry/999',
          '/write?id=999',
          '/reflect',
          '/settings',
        ]) {
          router.go(route);
          await tester.pumpAndSettle();
          if (route.contains('999')) {
            expect(find.text('Try again'), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        }
      }, large: true);
    },
  );
}
