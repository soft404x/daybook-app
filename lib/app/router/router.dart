import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/navigation.dart';
import '../theme/daybook.dart';
import '../widgetbook.dart';

const galleryPath = '/widgetbook';
GoRouter createRouter() => GoRouter(
  initialLocation: DaybookTab.journal.path,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => DaybookTab.journal.path),
    ShellRoute(
      builder: (context, state, child) => Scaffold(
        body: child,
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
            pageBuilder: (_, _) => NoTransitionPage(child: _Placeholder(tab)),
          ),
      ],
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
        if (kDebugMode && tab == DaybookTab.journal)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.push(galleryPath),
              child: Text(context.strings.gallery),
            ),
          ),
      ],
    ),
  );
}
