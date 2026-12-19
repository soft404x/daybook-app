import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../features/entry_editor/presentation/editor_page.dart';
import '../../features/journal/presentation/journal_cubit.dart';
import '../../features/journal/presentation/journal_page.dart';
import '../../features/journal/presentation/entry_detail.dart';
import '../../shared/widgets/controls.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/navigation.dart';
import '../theme/daybook.dart';
import '../widgetbook.dart';

const galleryPath = '/widgetbook';
GoRouter createRouter(GetIt services) => GoRouter(
  initialLocation: DaybookTab.journal.path,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => DaybookTab.journal.path),
    ShellRoute(
      builder: (context, state, child) => Scaffold(
        body: child,
        floatingActionButton:
            state.uri.path == DaybookTab.journal.path ||
                state.uri.path == DaybookTab.calendar.path
            ? FloatingActionButton(
                tooltip: context.strings.newEntry,
                onPressed: () => context.push('/write'),
                child: const DaybookIcon('plus', color: DaybookTokens.white),
              )
            : null,
        bottomNavigationBar: DaybookNavBar(
          selected: DaybookTab.values.firstWhere(
            (tab) => tab.path == state.uri.path,
          ),
          onSelected: (tab) => context.go(tab.path),
        ),
      ),
      routes: [
        for (final tab in DaybookTab.values)
          GoRoute(
            path: tab.path,
            pageBuilder: (_, _) => NoTransitionPage(
              child: tab == DaybookTab.journal
                  ? BlocProvider(
                      create: (_) => JournalCubit(services(), services()),
                      child: const JournalPage(),
                    )
                  : _Placeholder(tab),
            ),
          ),
      ],
    ),
    GoRoute(
      path: '/write',
      builder: (_, state) => EditorPage(
        repository: services(),
        id: int.tryParse(state.uri.queryParameters['id'] ?? ''),
        prompt: state.uri.queryParameters['prompt'] == 'true',
      ),
    ),
    GoRoute(
      path: '/entry/:id',
      builder: (_, state) => EntryDetail(
        repository: services(),
        id: int.tryParse(state.pathParameters['id']!) ?? -1,
      ),
    ),
    if (kDebugMode)
      GoRoute(path: galleryPath, builder: (_, _) => const Widgetbook()),
  ],
);

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.tab);
  final DaybookTab tab;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(DaybookTokens.edge),
      children: [
        Text(tab.label(context.strings), style: context.type.headlineMedium),
        const SizedBox(height: DaybookTokens.lg),
        Text(
          context.strings.pending,
          style: context.type.bodyLarge!.copyWith(color: context.tokens.muted),
        ),
      ],
    ),
  );
}
