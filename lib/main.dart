import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/di/services.dart';
import 'app/l10n/strings.dart';
import 'app/session.dart';
import 'app/theme/daybook.dart';
import 'core/notifications/reminders.dart';
import 'features/reflection/data/model_manager.dart';
import 'features/settings/data/preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureServices(GetIt.I);
  runApp(
    BlocProvider.value(
      value: GetIt.I<ModelManager>(),
      child: MainApp(
        router: GetIt.I<GoRouter>(),
        preferences: GetIt.I(),
        reminders: GetIt.I(),
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    required this.router,
    this.preferences,
    this.reminders,
  });
  final Reminders? reminders;
  final GoRouter router;
  final PreferencesCubit? preferences;
  @override
  Widget build(BuildContext context) {
    final prefs = preferences;
    if (prefs == null) return _app(null);
    return BlocProvider.value(
      value: prefs,
      child: BlocBuilder<PreferencesCubit, Map<String, Object>>(
        builder: (_, state) => _app(state),
      ),
    );
  }

  Widget _app(Map<String, Object>? settings) => MaterialApp.router(
    builder: settings == null
        ? null
        : (context, child) => Session(reminders: reminders, child: child!),
    locale: settings?['language'] == null || settings?['language'] == 'system'
        ? null
        : Locale(settings!['language'] as String),
    themeMode: ThemeMode.values.byName(
      settings?['theme'] as String? ?? 'system',
    ),
    debugShowCheckedModeBanner: false,
    routerConfig: router,
    theme: daybookTheme(Brightness.light),
    darkTheme: daybookTheme(Brightness.dark),
    onGenerateTitle: (context) => context.strings.app,
    supportedLocales: Strings.supportedLocales,
    localizationsDelegates: Strings.localizationsDelegates,
  );
}
