import 'dart:async';

import 'package:daybook/core/db/database.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/features/insights/presentation/writing_heatmap.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:drift/native.dart';

import 'package:daybook/app/di/services.dart';
import 'package:daybook/app/l10n/strings.dart';
import 'package:daybook/app/router/router.dart';
import 'package:daybook/app/theme/daybook.dart';
import 'package:daybook/main.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:daybook/shared/widgets/controls.dart';
import 'package:daybook/shared/widgets/navigation.dart';
import 'package:daybook/shared/widgets/notes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (name, file) in [
      ('Inter', 'Inter'),
      ('Noto Sans Khmer', 'Khmer'),
    ]) {
      await (FontLoader(
        name,
      )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });
  Future<void> launch(
    WidgetTester tester, {
    bool compact = false,
    bool rated = false,
  }) async {
    final d = tester.platformDispatcher;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = compact
        ? const Size(320, 600)
        : const Size(390, 844);
    d.localesTestValue = [compact ? const Locale('km') : const Locale('en')];
    d.platformBrightnessTestValue = compact
        ? Brightness.dark
        : Brightness.light;
    d.textScaleFactorTestValue = compact ? 2 : 1;
    final services = GetIt.asNewInstance();
    configureServices(
      services,
      database: DaybookDatabase(NativeDatabase.memory()),
    );
    addTearDown(() async {
      tester.view.reset();
      d.clearAllTestValues();
      await services.reset();
    });
    if (rated) {
      await services<JournalRepository>().save(
        title: '',
        body: 'Example',
        color: NoteColor.yellow,
        mood: Mood.good,
      );
    }
    await tester.pumpWidget(MainApp(router: services<GoRouter>()));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    // Drift releases its stream queries on the next event loop turn.
    await tester.pumpAndSettle();
  }

  void verifyIcons(WidgetTester tester, List<String> names, double side) {
    for (final name in names) {
      final icon = find.byWidgetPredicate(
        (w) => w is DaybookIcon && w.name == name,
      );
      expect(tester.getSize(icon), Size.square(side), reason: name);
    }
  }

  testWidgets('All five routes change tab and keep the navigation visible', (
    tester,
  ) async {
    await launch(tester);
    expect(find.byType(NavigationDestination),findsNWidgets(DaybookTab.values.length));
    for (final tab in DaybookTab.values) {
      final nav = find.byType(DaybookNavBar);
      final title = tab.label(Strings.of(tester.element(nav)));
      await tester.tap(find.descendant(of: nav, matching: find.text(title)));
      await tester.pumpAndSettle();
      expect(tester.widget<DaybookNavBar>(nav).selected, tab);
      expect(find.text(title), findsNWidgets(2));
      expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,tab.index);
    }
    await unmount(tester);
  });
  testWidgets('Gallery previews update locally and back returns to Journal', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Widget gallery'));
    await tester.pumpAndSettle();
    verifyIcons(tester, Mood.values.map((m) => m.name).toList(), 26);
    verifyIcons(tester, ['lock', 'key', 'next', 'hidden'], 20);
    verifyIcons(tester, ['back'], 24);
    expect(find.byType(StatNote), findsNWidgets(3));
    expect(
      tester.getSize(find.byType(MoodFace).first).width,
      lessThanOrEqualTo(DaybookTokens.tile),
    );
    await tester.tap(find.bySemanticsLabel('Pink'));
    await tester.tap(find.text('Okay'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<StackedNote>(find.byType(StackedNote)).color,
      NoteColor.pink,
    );
    expect(tester.widget<MoodPicker>(find.byType(MoodPicker)).value, Mood.okay);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    await tester.tap(find.byTooltip("Back"));
    await tester.pumpAndSettle();
    expect(find.byType(DaybookNavBar), findsOneWidget);
    await unmount(tester);
  });
  testWidgets('Small phone with Khmer, dark mode and double text size', (
    tester,
  ) async {
    await launch(tester, compact: true);
    final context = tester.element(find.byType(DaybookNavBar));
    expect(context.strings.localeName, 'km');
    expect(context.tokens.background, DaybookTokens.black);
    expect(MediaQuery.textScalerOf(context).scale(10), 20);
    unawaited(GoRouter.of(context).push<void>(galleryPath));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(SettingsGroup),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('Write, autosave, resume, publish, edit and delete', (
    tester,
  ) async {
    await launch(tester);
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('New entry'));
    await tester.enterText(find.byType(TextFormField).first, 'First note');
    await tester.enterText(find.byType(TextFormField).last, 'A calm morning');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Draft saved'), findsOneWidget);
    await tap(find.byTooltip('Close'));
    expect(find.text('Draft'), findsOneWidget);
    await tap(find.text('First note'));
    expect(find.text('A calm morning'), findsOneWidget);
    await tap(find.bySemanticsLabel('Pink'));
    await tap(find.text('Good'));
    await tap(find.text('Add tag'));
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'gratitude',
    );
    await tap(find.text('Add'));
    await tap(find.text('Save'));
    expect(find.text('Draft'), findsNothing);
    await tap(find.text('First note'));
    expect(find.text('#gratitude'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    await tap(find.text('Edit entry'));
    await tester.enterText(find.byType(TextFormField).first, 'Edited note');
    await tap(find.text('Save'));
    expect(find.text('Edited note'), findsOneWidget);
    await tap(find.byTooltip('More options'));
    await tap(find.text('Delete entry'));
    await tap(find.text('Delete'));
    expect(find.text('Edited note'), findsNothing);
    expect(find.byType(DaybookNavBar), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Khmer editor fits small screens with the keyboard visible', (
    tester,
  ) async {
    await launch(tester, compact: true);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets(
    'Create a folder, write inside it, find the entry and move it out',
    (tester) async {
      await launch(tester);
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Folders'));
      await tap(find.text('New folder'));
      await tester.enterText(find.byType(TextFormField), 'Ideas');
      await tester.pumpAndSettle();
      await tap(find.text('Save'));
      expect(find.byType(AlertDialog), findsNothing);
      await tap(find.text('Ideas'));
      await tap(find.byType(FloatingActionButton));
      await tester.enterText(find.byType(TextFormField).first, 'Morning pages');
      await tester.pumpAndSettle();
      await tap(find.text('Save'));
      expect(find.text('Morning pages'), findsOneWidget);
      await tap(find.byTooltip('Back'));
      expect(find.text('1 entry'), findsOneWidget);
      await tap(find.text('Journal'));
      await tap(find.byTooltip('Search'));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(find.byType(TextField), 'MORNING');
      await tester.pumpAndSettle();
      await tap(find.text('Morning pages'));
      await tap(find.byTooltip('More options'));
      await tap(find.text('Move to folder'));
      await tap(find.text('No folder'));
      await tap(find.byTooltip('Back'));
      await tap(find.byTooltip('Clear filters'));
      expect(find.text('0 entries'), findsOneWidget);
      await unmount(tester);
    },
  );
  testWidgets('Calendar writes to the selected day and follows month changes', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Chosen day');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Chosen day'), findsOneWidget);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Chosen day'), findsNothing);
    await unmount(tester);
  });
  testWidgets('Calendar and Collections use Khmer at double text size', (
    tester,
  ) async {
    await launch(tester, compact: true);
    final router = GoRouter.of(tester.element(find.byType(DaybookNavBar)));
    for (final path in ['/calendar', '/collections']) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await unmount(tester);
  });

  testWidgets(
    'Insights changes period, shows mood details and opens the heatmap',
    (tester) async {
      await launch(tester, rated: true);
      await tester.tap(find.text('Insights'));
      await tester.pumpAndSettle();
      expect(find.text('4.0'), findsOneWidget);
      expect(find.text('Mood this week'), findsOneWidget);
      for (final period in ['Month', 'Year', 'Week']) {
        await tester.tap(find.text(period));
        await tester.pumpAndSettle();
        expect(find.text('Mood this ${period.toLowerCase()}'), findsOneWidget);
      }
      final finder = find.byType(LineChart);
      final chart = tester.widget<LineChart>(finder);
      final spot = chart.data.lineBarsData.single.spots.single;
      final rect = tester.getRect(finder);
      final pointer = await tester.startGesture(
        Offset(
          // The Sunday point sits on the exclusive right hit-test boundary.
          rect.left + (rect.width * spot.x / 6).clamp(1.0, rect.width - 1),
          rect.top + rect.height * 0.3,
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Good · 4.0/5'), findsOneWidget);
      await pointer.up();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(WritingHeatmap));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(WritingHeatmap),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.textContaining('1 entry'),
        ),
        findsOneWidget,
      );
      await unmount(tester);
    },
  );
  testWidgets(
    'Small dark Khmer Insights handles double text and a single rating',
    (tester) async {
      await launch(tester, compact: true, rated: true);
      GoRouter.of(tester.element(find.byType(DaybookNavBar))).go('/insights');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byType(WritingHeatmap), 180);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await unmount(tester);
    },
  );
}
