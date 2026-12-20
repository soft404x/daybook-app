import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:daybook/app/l10n/strings_en.dart';
import 'package:daybook/app/di/services.dart';
import 'package:daybook/core/db/database.dart';
import 'package:daybook/core/security/vault.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/features/reflection/data/local_llm_engine.dart';
import 'package:daybook/features/reflection/data/model_manager.dart';
import 'package:daybook/features/reflection/data/reflection_service.dart';
import 'package:daybook/features/reflection/domain/router.dart';
import 'package:daybook/features/reflection/domain/rules.dart';
import 'package:daybook/features/settings/data/preferences.dart';
import 'package:daybook/main.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class Stub implements LocalGenerator {
  Stub(this.answer);
  final Future<String> Function() answer;
  int calls = 0;
  String prompt = '';
  bool cancelled = false;
  @override
  Future<bool> get available async => true;
  @override
  Future<String> generate(String prompt) {
    calls++;
    this.prompt = prompt;
    return answer();
  }

  @override
  void cancel() {
    cancelled = true;
  }
}

Entry note(String text, {Mood? mood, int day = 1}) => Entry(
  id: day,
  title: '',
  body: text,
  noteColor: NoteColor.yellow,
  mood: mood,
  createdAt: DateTime(2026, 6, day),
  updatedAt: DateTime(2026, 6, day),
  isLocked: false,
  draft: false,
);
void main() {
  setUpAll(() => initializeDateFormatting());
  test('weekly patterns use average, weekdays, repeated tags and public notes only', () async {
    final engine = RuleBasedEngine(tags: (id) async => ['garden']);
    final rows = [
      note('Reading', mood: Mood.great),
      note('Reading', day: 2, mood: Mood.low),
      note('Other').copyWith(draft: true),
      note('Other').copyWith(isLocked: true),
    ];
    final cards = await engine.weeklyInsights(rows);
    expect(cards.first.body, contains('3.5/5'));
    expect(cards.first.body, contains('Tuesday'));
    expect(cards.first.headline, contains('Monday'));
    expect(cards.map((c) => c.headline).join(), contains('garden'));
    expect(cards.map((c) => c.headline).join(), contains('reading'));
    expect(await engine.weekSummary(rows), contains('2 entries'));
    expect(await engine.weeklyInsights([]), isEmpty);
  });
  test('weekly cards report mood shift and usual time from the data', () async {
    Entry at(int day, int hour, Mood mood) => note(
      'x',
      day: day,
      mood: mood,
    ).copyWith(createdAt: DateTime(2026, 6, day, hour));
    final rows = [
      at(5, 19, Mood.great),
      at(3, 18, Mood.good),
      at(2, 20, Mood.low),
      at(1, 9, Mood.rough),
    ];
    final cards = await RuleBasedEngine().weeklyInsights(rows);
    final shift = cards.firstWhere((c) => c.headline == StringsEn().trendUp);
    expect(shift.body, contains('1.5/5 to 4.5/5'));
    expect(
      cards.firstWhere((c) => c.headline.contains('evening')).body,
      contains('3 entries'),
    );
    expect(moodShift(rows.take(3)), isNull);
    expect(
      moodShift([for (var d = 1; d < 6; d++) at(d, 9, Mood.good)]),
      isNull,
    );
  });
  test('model sentences must stick to the note', () {
    const text = 'Meetings all day. Too tired to cook.';
    bool check(String reply) => LocalLlmEngine.grounded(reply, text);
    expect(
      check('You had meetings all day and were too tired to cook.'),
      isTrue,
    );
    expect(check('You managed to cook dinner for your family.'), isFalse);
    expect(check('You had 16 meetings all day.'), isFalse);
  });
  test('weekly, Khmer and hard days never reach the model', () async {
    final stub = Stub(() async => '{"body":"You wrote a note."}');
    final engine = ReflectionEngineRouter(
      RuleBasedEngine(),
      LocalLlmEngine(stub),
    );
    await engine.weeklyInsights([note('Morning')]);
    expect(engine.weeklyUsedModel, isFalse);
    await engine.weekSummary([note('Morning')]);
    await engine.reflectOnEntry(note('សួស្ដី'));
    await engine.reflectOnEntry(note('Too tired to cook', mood: Mood.low));
    expect(stub.calls, 0);
  });
  test('danger signals bypass model and never supply actions', () async {
    final stub = Stub(() async => '{}');
    final engine = ReflectionEngineRouter(
      RuleBasedEngine(),
      LocalLlmEngine(stub),
    );
    for (final input in [
      'I feel unsafe',
      'I want to end my life',
      'ខ្ញុំចង់ស្លាប់',
    ]) {
      final e = note(input);
      final reply = await engine.reflectOnEntry(e);
      expect(reply.action, isEmpty);
      expect((await engine.weeklyInsights([e])).single.action, isEmpty);
      expect(await engine.weekSummary([e]), reply.body);
    }
    expect(stub.calls, 0);
  });
  test(
    'strict JSON validates a second reply and rejects unsupported advice',
    () async {
      var first = true;
      final stub = Stub(() async {
        if (first) {
          first = false;
          return 'invalid';
        }
        return jsonEncode({
          'body': 'You watched the morning sunshine on the second try.',
        });
      });
      final engine = ReflectionEngineRouter(
        RuleBasedEngine(),
        LocalLlmEngine(stub),
      );
      expect(
        (await engine.reflectOnEntry(
          note('Watched the morning sunshine, second try'),
        )).body,
        allOf(
          startsWith('You watched the morning sunshine'),
          contains('You mentioned'),
        ),
      );
      expect(stub.calls, 2);
      final invalid = Stub(
        () async => '{"body":"You should take medication this morning."}',
      );
      final fallback = ReflectionEngineRouter(
        RuleBasedEngine(),
        LocalLlmEngine(invalid),
      );
      expect(
        (await fallback.reflectOnEntry(note('Morning'))).body,
        isNot(contains('medication')),
      );
      expect(invalid.calls, 2);
      expect(
        (await engine.reflectOnEntry(note('សួស្ដី'))).body,
        contains('អ្នក'),
      );
      expect(
        (await engine.weeklyInsights([note('Morning')])).first.type,
        InsightType.win,
      );
    },
  );
  test(
    'a single deadline cancels inference and returns offline text',
    () async {
      final pending = Completer<String>();
      final stub = Stub(() => pending.future);
      final engine = ReflectionEngineRouter(
        RuleBasedEngine(),
        LocalLlmEngine(stub, timeout: const Duration(milliseconds: 10)),
      );
      expect((await engine.reflectOnEntry(note('Music'))).body, isNotEmpty);
      expect(stub.cancelled, isTrue);
      pending.complete('{}');
      expect(stub.calls, 1);
    },
  );
  test('download resume is bound to the expected offset and bad files fail verification', () async {
    expect(ModelManager.validRange('bytes 10-491400031/491400032', 10), isTrue);
    expect(ModelManager.validRange('bytes 0-491400031/491400032', 10), isFalse);
    final temp = await Directory.systemTemp.createTemp('daybook-test');
    addTearDown(() => temp.delete(recursive: true));
    final partial = File('${temp.path}/fixture.part');
    await partial.writeAsString('ab');
    await partial.writeAsString('c', mode: FileMode.append);
    const expected =
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad';
    expect(await ModelManager.verify(partial.path, expected: expected), isTrue);
    await partial.writeAsString('abd');
    expect(
      await ModelManager.verify(partial.path, expected: expected),
      isFalse,
    );
    expect(await ModelManager.verify(partial.path), isFalse);
  });
  test('accepting twice is atomic and locking removes derived text from ordinary tables', () async {
    final services = GetIt.asNewInstance();
    configureServices(
      services,
      database: DaybookDatabase(NativeDatabase.memory()),
    );
    addTearDown(services.reset);
    final service = services<ReflectionService>();
    final id = await service.journal.save(
      title: 'Sample',
      body: 'Reading',
      color: NoteColor.blue,
    );
    final item = (await service.weekly()).first;
    await Future.wait([
      service.store.decide(item, true),
      service.store.decide(item, true),
    ]);
    final db = services<DaybookDatabase>();
    expect(await db.select(db.planItems).get(), hasLength(1));
    await service.store.planOnce('Sample step', source: id);
    final vault = services<Vault>();
    await vault.setEntry(id, true);
    expect(await service.weekly(), isEmpty);
    expect(await db.select(db.planItems).get(), hasLength(1));
    await vault.setEntry(id, false);
    expect(await db.select(db.planItems).get(), hasLength(2));
  });
  testWidgets('weekly card leads to a checkable plan on Journal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final services = GetIt.asNewInstance();
    configureServices(
      services,
      database: DaybookDatabase(NativeDatabase.memory()),
    );
    await services<JournalRepository>().save(
      title: 'Sample',
      body: 'Reading',
      color: NoteColor.blue,
    );
    final router = services<GoRouter>();
    await tester.pumpWidget(MainApp(router: router));
    await tester.pumpAndSettle();
    router.go('/reflect');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to plan'));
    await tester.pumpAndSettle();
    expect(find.text('You’ve reviewed this week’s cards.'), findsOneWidget);
    await tester.tap(find.text('Back to journal'));
    await tester.pumpAndSettle();
    expect(find.text('Tomorrow'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await services.reset();
  });
  testWidgets(
    'editor reflection survives publishing and is invalidated after editing',
    (tester) async {
      final services = GetIt.asNewInstance();
      configureServices(
        services,
        database: DaybookDatabase(NativeDatabase.memory()),
      );
      final router = services<GoRouter>();
      await tester.pumpWidget(MainApp(router: router));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New entry'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'A short note');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reflect'));
      await tester.pumpAndSettle();
      expect(find.text('On-device reflection'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final repo = services<JournalRepository>();
      final entry = (await repo.published()).single;
      expect(entry.aiReflection, isNotNull);
      await repo.save(
        id: entry.id,
        title: '',
        body: 'Changed',
        color: entry.noteColor,
      );
      expect((await repo.get(entry.id))!.aiReflection, isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await services.reset();
    },
  );
  testWidgets(
    'Khmer onboarding, model controls and weekly cards fit narrow screens at double size',
    (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.localesTestValue = [const Locale('km')];
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      addTearDown(tester.view.reset);
      final services = GetIt.asNewInstance();
      configureServices(
        services,
        database: DaybookDatabase(NativeDatabase.memory()),
      );
      final prefs = services<PreferencesCubit>();
      final router = services<GoRouter>();
      await services<JournalRepository>().save(
        title: 'ថ្ងៃនេះ',
        body: 'សួស្ដី',
        color: NoteColor.blue,
      );
      await tester.pumpWidget(
        BlocProvider.value(
          value: services<ModelManager>(),
          child: MainApp(router: router, preferences: prefs),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ទាញយក'), findsOneWidget);
      await prefs.update('welcome', true);
      await tester.pumpAndSettle();
      for (final route in ['/settings', '/reflect']) {
        router.go(route);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text('បន្ថែមទៅផែនការ'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await services.reset();
    },
  );
}
