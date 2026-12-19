import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/di/services.dart';
import 'app/l10n/strings.dart';
import 'app/theme/daybook.dart';

void main() {
  configureServices(GetIt.I);
  runApp(MainApp(router: GetIt.I<GoRouter>()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.router});
  final GoRouter router;
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    routerConfig: router,
    theme: daybookTheme(Brightness.light),
    darkTheme: daybookTheme(Brightness.dark),
    onGenerateTitle: (context) => context.strings.app,
    supportedLocales: Strings.supportedLocales,
    localizationsDelegates: Strings.localizationsDelegates,
  );
}
