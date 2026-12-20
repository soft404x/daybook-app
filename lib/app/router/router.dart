import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/calendar/presentation/calendar_cubit.dart';
import '../../features/calendar/presentation/calendar_page.dart';
import '../../features/collections/presentation/collections_cubit.dart';
import '../../features/collections/presentation/collections_page.dart';
import '../../features/entry_editor/presentation/editor_page.dart';
import '../../features/insights/presentation/insights_cubit.dart';
import '../../features/insights/presentation/insights_page.dart';
import '../../features/journal/presentation/entry_detail.dart';
import '../../features/journal/presentation/journal_cubit.dart';
import '../../features/journal/presentation/journal_page.dart';
import '../../features/reflection/data/reflection_service.dart';
import '../../features/reflection/presentation/reflect_page.dart';
import '../../features/settings/data/preferences.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../shared/models/note.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/journal_ui.dart';
import '../../shared/widgets/navigation.dart';
import '../theme/daybook.dart';
import '../widgetbook.dart';

const galleryPath = '/widgetbook';
GoRouter createRouter(GetIt services) => GoRouter(
  initialLocation: DaybookTab.journal.path,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => DaybookTab.journal.path),
    ShellRoute(
      builder: (context, state, child) => RepositoryProvider.value(
        value: services<ReflectionService>(),
        child: Scaffold(
          body: child,
          floatingActionButton: state.uri.path == DaybookTab.journal.path
              ? FloatingActionButton(
                  tooltip: context.strings.newEntry,
                  onPressed: () => context.push('/write'),
                  child: const DaybookIcon('plus', color: DaybookTokens.white),
                )
              : null,
          bottomNavigationBar: DaybookNavBar(
            selected: DaybookTab.values.firstWhere(
              (tab) => tab.path == state.uri.path,
              orElse: () => DaybookTab.journal,
            ),
            onSelected: (tab) => context.go(tab.path),
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: '/collections',
          builder: (context, state) {
            final labels = {
              for (final mood in Mood.values) mood: context.moodName(mood),
            };
            return BlocProvider(
              key: ValueKey(context.strings.localeName),
              create: (_) => CollectionsCubit(services(), services(), labels),
              child: CollectionsPage(
                focus: state.uri.queryParameters['search'] == 'true',
              ),
            );
          },
        ),
        for (final tab in DaybookTab.values)
          GoRoute(
            path: tab.path,
            pageBuilder: (_, _) => NoTransitionPage(
              child: tab == DaybookTab.journal
                  ? BlocProvider(
                      create: (_) => JournalCubit(services(), services()),
                      child: const JournalPage(),
                    )
                  : tab == DaybookTab.calendar
                  ? BlocProvider(
                      create: (_) => CalendarCubit(services()),
                      child: const CalendarPage(),
                    )
                  : tab == DaybookTab.insights
                  ? BlocProvider(
                      create: (_) => InsightsCubit(services(), services()),
                      child: const InsightsPage(),
                    )
                  : tab == DaybookTab.settings
                  ? BlocProvider.value(
                      value: services<PreferencesCubit>(),
                      child: SettingsPage(
                        backups: services(),
                        reminders: services(),
                        journal: services(),
                      ),
                    )
                  : const ReflectPage(),
            ),
          ),
      ],
    ),
    GoRoute(
      path: '/write',
      builder: (_, state) => RepositoryProvider.value(
        value: services<ReflectionService>(),
        child: EditorPage(
          key: ValueKey(state.uri),
          voice: state.uri.queryParameters["voice"] == "true",
          repository: services(),
          id: int.tryParse(state.uri.queryParameters['id'] ?? ''),
          selectedDate: DateTime.tryParse(
            state.uri.queryParameters['date'] ?? '',
          ),
          folderId: int.tryParse(state.uri.queryParameters['folder'] ?? ''),
          prompt: state.uri.queryParameters['prompt'] == 'true',
        ),
      ),
    ),
    GoRoute(
      path: '/entry/:id',
      builder: (_, state) => RepositoryProvider.value(
        value: services<ReflectionService>(),
        child: EntryDetail(
          key: ValueKey(state.pathParameters['id']),
          folders: services(),
          repository: services(),
          id: int.tryParse(state.pathParameters['id']!) ?? -1,
        ),
      ),
    ),
    if (kDebugMode)
      GoRoute(path: galleryPath, builder: (_, _) => const Widgetbook()),
  ],
);
