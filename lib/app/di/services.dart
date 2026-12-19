import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/database.dart';
import '../../features/journal/data/journal_repository.dart';
import '../../features/collections/data/collection_repository.dart';
import '../../features/reflection/data/reflection_repository.dart';
import '../../features/insights/domain/statistics.dart';
import '../../features/insights/domain/insights.dart';
import '../router/router.dart';

void configureServices(GetIt services, {DaybookDatabase? database}) {
  services.registerLazySingleton<DaybookDatabase>(
    () => database ?? DaybookDatabase.open(),
    dispose: (db) => db.close(),
  );
  services.registerLazySingleton(() => JournalRepository(services()));
  services.registerLazySingleton(() => CollectionRepository(services()));
  services.registerLazySingleton(() => ReflectionRepository(services()));
  services.registerSingleton(const CurrentStreak());
  services.registerSingleton(const CalculateStatistics());
  services.registerSingleton(BuildInsights(services()));
  services.registerLazySingleton<GoRouter>(
    () => createRouter(services),
    dispose: (router) => router.dispose(),
  );
}
