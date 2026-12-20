import 'package:daybook/app/di/services.dart';
import 'package:daybook/core/db/database.dart';
import 'package:daybook/core/notifications/reminders.dart';
import 'package:daybook/features/settings/data/preferences.dart';
import 'package:daybook/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

void main() {
  test('daily reminder follows local time over daylight saving', () {
    zones.initializeTimeZones();
    final zone = tz.getLocation('America/New_York');
    final now = tz.TZDateTime(zone, 2026, 3, 7, 22);
    final next = Reminders.next(now, 21 * 60);
    expect(next, tz.TZDateTime(zone, 2026, 3, 8, 21));
    expect(next.difference(now).inHours, 22);
  });
  test('nudges target just the next unwritten day of an active streak', () {
    final now = tz.TZDateTime.utc(2026, 3, 4, 15);
    expect(Reminders.nudgeTime(now, null, -1), isNull);
    expect(Reminders.nudgeTime(now, DateTime.utc(2026, 3, 2), -1), isNull);
    expect(
      Reminders.nudgeTime(now, DateTime.utc(2026, 3, 3), -1),
      tz.TZDateTime.utc(2026, 3, 4, 21),
    );
    expect(
      Reminders.nudgeTime(now, now, 1260),
      tz.TZDateTime.utc(2026, 3, 5, 21, 30),
    );
  });
  testWidgets(
    'onboarding persists and the privacy screen respects the lock delay',
    (tester) async {
      final services = GetIt.asNewInstance();
      configureServices(
        services,
        database: DaybookDatabase(NativeDatabase.memory()),
      );
      final prefs = services<PreferencesCubit>();
      final router = services<GoRouter>();
      await tester.pumpWidget(MainApp(router: router, preferences: prefs));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Skip AI for now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip AI for now'));
      await tester.pumpAndSettle();
      await prefs.load();
      expect(prefs.onboarded, isTrue);
      router.go('/settings');
      await tester.pumpAndSettle();
      expect(find.text('App lock'), findsOneWidget);
      await prefs.update('protected', true);
      for (final delay in [5, 0]) {
        await prefs.update('delay', delay);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Welcome back'),
          delay == 0 ? findsOneWidget : findsNothing,
        );
      }
      await tester.ensureVisible(find.text('1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1'));
      await tester.ensureVisible(find.byTooltip('Erase last digit'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Erase last digit'));
      await tester.pumpAndSettle();
      expect(find.text('App lock'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await services.reset();
    },
  );
}
