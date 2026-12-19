import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/models/note.dart';
import '../shared/widgets/controls.dart';
import '../shared/widgets/notes.dart';
import 'theme/daybook.dart';

typedef _Preview = ({Mood mood, NoteColor color, bool lock, bool hide});

class _GalleryCubit extends Cubit<_Preview> {
  _GalleryCubit()
    : super((
        mood: Mood.good,
        color: NoteColor.yellow,
        lock: true,
        hide: false,
      ));
  void update({Mood? mood, NoteColor? color, bool? lock, bool? hide}) => emit((
    mood: mood ?? state.mood,
    color: color ?? state.color,
    lock: lock ?? state.lock,
    hide: hide ?? state.hide,
  ));
}

class Widgetbook extends StatelessWidget {
  const Widgetbook({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => _GalleryCubit(), child: const _Examples());
}

class _Examples extends StatelessWidget {
  const _Examples();
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final cubit = context.watch<_GalleryCubit>();
    final p = cubit.state;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.maybePop(context),
          icon: const FlipDirection(child: DaybookIcon("back")),
        ),
        title: Text(s.gallery),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(DaybookTokens.edge),
          children: [
            StackedNote(
              color: p.color,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.prompt,
                    style: context.type.labelMedium!.copyWith(
                      color: DaybookTokens.black,
                    ),
                  ),
                  const SizedBox(height: DaybookTokens.sm),
                  Text(
                    s.question,
                    style: context.type.titleMedium!.copyWith(
                      color: DaybookTokens.black,
                    ),
                  ),
                  const SizedBox(height: DaybookTokens.edge),
                  TagChip(s.tag),
                ],
              ),
            ),
            const SizedBox(height: DaybookTokens.lg),
            Text(s.color),
            NoteColorPicker(
              value: p.color,
              onChanged: (c) => cubit.update(color: c),
            ),
            const SizedBox(height: DaybookTokens.md),
            Text(s.mood),
            const SizedBox(height: DaybookTokens.sm),
            MoodPicker(
              value: p.mood,
              onChanged: (m) => cubit.update(mood: m),
            ),
            const SizedBox(height: DaybookTokens.lg),
            const _Stats(),
            const SizedBox(height: DaybookTokens.lg),
            Text(s.privacy, style: context.type.titleSmall),
            const SizedBox(height: DaybookTokens.sm),
            const _Settings(),
          ],
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final format = NumberFormat.decimalPattern(s.localeName);
    final samples = [
      (NoteColor.yellow, 12, s.streak),
      (NoteColor.purple, 28, s.entries),
      (NoteColor.pink, 4.1, s.average),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final columns =
            MediaQuery.textScalerOf(context).scale(DaybookTokens.md) >
                    DaybookTokens.edge ||
                box.maxWidth < DaybookTokens.target * 6
            ? 1
            : 3;
        return Wrap(
          spacing: DaybookTokens.sm,
          runSpacing: DaybookTokens.sm,
          children: [
            for (final (color, value, label) in samples)
              SizedBox(
                width:
                    (box.maxWidth - DaybookTokens.sm * (columns - 1)) / columns,
                child: StatNote(
                  color: color,
                  value: format.format(value),
                  label: label,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings();
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final cubit = context.watch<_GalleryCubit>();
    final p = cubit.state;
    return SettingsGroup(
      children: [
        SettingsRow(
          icon: 'lock',
          title: s.lock,
          subtitle: s.pin,
          trailing: Switch(
            value: p.lock,
            onChanged: (v) => cubit.update(lock: v),
          ),
        ),
        SettingsRow(
          icon: 'key',
          title: s.change,
          onTap: p.lock
              ? () => showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(s.change),
                    content: Text(s.pending),
                  ),
                )
              : null,
        ),
        SettingsRow(
          icon: 'hidden',
          title: s.hide,
          trailing: Switch(
            value: p.hide,
            onChanged: (v) => cubit.update(hide: v),
          ),
        ),
      ],
    );
  }
}
