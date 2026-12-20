import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/database.dart';
import '../../core/notifications/reminders.dart';
import '../../core/security/protection.dart';
import '../../core/security/vault.dart';
import '../../features/collections/data/collection_repository.dart';
import '../../features/insights/domain/insights.dart';
import '../../features/insights/domain/statistics.dart';
import '../../features/journal/data/journal_repository.dart';
import '../../features/reflection/data/local_llm_engine.dart';
import '../../features/reflection/data/model_manager.dart';
import '../../features/reflection/data/reflection_repository.dart';
import '../../features/reflection/data/reflection_service.dart';
import '../../features/reflection/domain/router.dart';
import '../../features/reflection/domain/rules.dart';
import '../../features/settings/data/backups.dart';
import '../../features/settings/data/preferences.dart';
import '../router/router.dart';

void configureServices(GetIt services, {DaybookDatabase? database}) {
  services.registerLazySingleton<DaybookDatabase>(
    () => database ?? DaybookDatabase.open(),
    dispose: (db) => db.close(),
  );
  final temporary =
      database != null ||
      kDebugMode && const bool.fromEnvironment('DAYBOOK_DEMO');
  services.registerSingleton(
    Protection(temporary ? EphemeralStore() : const DeviceStore()),
  );
  services.registerSingleton(
    PreferencesCubit(
      temporary ? MemoryPreferences() : DevicePreferences(),
      services(),
      native: database == null,
    ),
    dispose: (c) => c.close(),
  );
  services.registerLazySingleton(() => Vault(services(), services()));
  services.registerLazySingleton(() => Backups(services(), services()));
  services.registerLazySingleton(
    () => Reminders(services()),
    dispose: (r) => r.dispose(),
  );
  services.registerLazySingleton(() => JournalRepository(services()));
  services.registerLazySingleton(() => CollectionRepository(services()));
  services.registerLazySingleton(() => ReflectionRepository(services()));
  services.registerLazySingleton(
    () => ModelManager(services(), services()),
    dispose: (m) => m.close(),
  );
  services.registerLazySingleton(
    () => RuleBasedEngine(tags: services<JournalRepository>().tagsFor),
  );
  services.registerLazySingleton(
    () => ReflectionService(
      services(),
      services(),
      ReflectionEngineRouter(
        services<RuleBasedEngine>(),
        LocalLlmEngine(PhoneGenerator(services()), rules: services()),
      ),
      services(),
    ),
  );
  services.registerSingleton(const CurrentStreak());
  services.registerSingleton(const CalculateStatistics());
  services.registerSingleton(BuildInsights(services()));
  services.registerLazySingleton<GoRouter>(
    () => createRouter(services),
    dispose: (router) => router.dispose(),
  );
}
