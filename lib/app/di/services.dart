import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../router/router.dart';

void configureServices(GetIt services) {
  services.registerLazySingleton<GoRouter>(
    createRouter,
    dispose: (router) => router.dispose(),
  );
}
