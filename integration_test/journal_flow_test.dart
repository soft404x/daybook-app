import 'dart:io';

import 'package:daybook/app/di/services.dart';
import 'package:daybook/core/db/database.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/features/reflection/data/model_manager.dart';
import 'package:daybook/features/settings/data/preferences.dart';
import 'package:daybook/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Write, reflect, plan, reopen and delete an entry', (
    tester,
  ) async {
    final temp = await Directory.systemTemp.createTemp('daybook-flow-');
    final file = File('${temp.path}/journal.sqlite');
    final services = GetIt.asNewInstance();
    Future<void> launch() async {
      configureServices(
        services,
        database: DaybookDatabase(NativeDatabase(file)),
      );
      final preferences = services<PreferencesCubit>();
      await preferences.update('language', 'en');
      await tester.pumpWidget(
        BlocProvider.value(
          value: services<ModelManager>(),
          child: MainApp(
            router: services<GoRouter>(),
            preferences: preferences,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> stop() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await services.reset();
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    try {
      await launch();
      await tap(find.text('Skip AI for now'));
      await tap(find.byTooltip('New entry'));
      await tester.enterText(find.byType(TextFormField).first, 'Morning walk');
      await tester.enterText(
        find.byType(TextFormField).last,
        'A sunny path by the trees.',
      );
      await tester.pumpAndSettle();
      await tap(find.text('Save'));
      await tap(find.text('Morning walk'));
      expect(find.text('On-device reflection'), findsOneWidget);
      await tap(find.byTooltip('Back'));
      await tap(find.text('Reflect'));
      await tap(find.text('Add to plan'));
      await tap(find.text('Back to journal'));
      await tap(find.byType(Checkbox));
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      await stop();
      await launch();
      await tap(find.text('Skip AI for now'));
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      await tap(find.text('Morning walk'));
      await tap(find.byTooltip('More options'));
      await tap(find.text('Delete entry'));
      await tap(find.text('Delete'));
      expect(find.text('Morning walk'), findsNothing);
      expect((await services<JournalRepository>().published()).length, 0);
    } finally {
      await stop();
      await temp.delete(recursive: true);
    }
  });
}
