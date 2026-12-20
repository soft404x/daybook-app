import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/models/note.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/notes.dart';
import '../../reflection/data/model_manager.dart';
import '../../reflection/presentation/model_panel.dart';
import '../../settings/data/preferences.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  bool busy = false, failed = false;
  Future<void> start() async {
    setState(() => busy = true);
    try {
      await context.read<PreferencesCubit>().update('welcome', true);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(T.lg, T.edge, T.lg, T.sm),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Hero(),
                    Text(s.welcomeTitle, style: context.type.headlineMedium),
                    const SizedBox(height: T.md),
                    for (final (icon, title, subtitle) in [
                      ('shield', s.onPhone, s.noAccount),
                      ('introCpu', s.localAI, s.localOnly),
                      ('introOffline', s.offline, s.anywhere),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: T.note),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: context.tokens.surface,
                              radius: T.card,
                              child: DaybookIcon(icon),
                            ),
                            const SizedBox(width: T.note),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: context.type.titleSmall),
                                  Text(
                                    subtitle,
                                    style: context.type.bodySmall!.copyWith(
                                      color: context.tokens.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.all(T.edge),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(T.card),
                        border: Border.all(color: context.tokens.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.optionalModel, style: context.type.titleSmall),
                          const SizedBox(height: T.sm),
                          if (context.read<ModelManager?>() case final manager?)
                            ModelPanel(manager, welcome: true)
                          else
                            Text(s.rules),
                        ],
                      ),
                    ),
                    const SizedBox(height: T.lg),
                    const Spacer(),
                    if (failed) Text(s.writeError),
                    FilledButton(
                      onPressed: busy ? null : start,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(T.row),
                        foregroundColor: context.tokens.background,
                        backgroundColor: context.tokens.ink,
                      ),
                      child: Text(s.start),
                    ),
                    TextButton(
                      onPressed: busy ? null : start,
                      child: Text(s.skipAI),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    Widget note(
      NoteColor color,
      String title,
      String body,
      double angle, {
      String? icon,
    }) => Transform.rotate(
      angle: angle,
      child: SizedBox(
        width: color == NoteColor.pink ? T.heroFront : T.heroNote,
        child: StickyNote(
          color: color,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.paper(context.type.titleSmall)),
              const SizedBox(height: T.xs),
              Text(body, style: context.paper(context.type.bodySmall)),
              if (icon != null) ...[
                const SizedBox(height: T.sm),
                DaybookIcon(icon, color: T.black),
              ],
              const SizedBox(height: T.sm),
            ],
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: MediaQuery.withNoTextScaling(
          child: SizedBox(
            width: T.heroWidth,
            height: T.heroHeight,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: T.lg,
                  child: note(
                    NoteColor.purple,
                    s.tomorrow,
                    s.examplePlan,
                    -.12,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: T.xl,
                  child: note(
                    NoteColor.yellow,
                    s.exampleDay,
                    s.exampleWalk,
                    .11,
                    icon: 'introGood',
                  ),
                ),
                Positioned(
                  left: T.row,
                  bottom: T.sm,
                  child: note(
                    NoteColor.pink,
                    s.exampleTitle,
                    s.exampleBody,
                    -.025,
                    icon: 'introGreat',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
