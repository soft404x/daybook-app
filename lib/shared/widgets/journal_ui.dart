import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme/daybook.dart';
import '../models/note.dart';
import 'controls.dart';

typedef T = DaybookTokens;

extension JournalView on BuildContext {
  TextStyle paper(TextStyle? style) => style!.copyWith(color: T.black);
  String dateLine(DateTime date) {
    final locale = strings.localeName;
    return '${(locale == 'en' ? DateFormat('EEE, d MMM', locale) : DateFormat.MMMEd(locale)).format(date)} · ${DateFormat.jm(locale).format(date)}';
  }

  String moodName(Mood mood) => switch (mood) {
    Mood.great => strings.great,
    Mood.good => strings.good,
    Mood.okay => strings.okay,
    Mood.low => strings.low,
    Mood.rough => strings.rough,
  };
  void message(String text) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class JournalAction extends StatelessWidget {
  const JournalAction(this.icon, this.label, this.action, {super.key});
  final String icon, label;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: action,
    icon: DaybookIcon(
      icon,
      color: action == null ? context.tokens.muted : context.tokens.ink,
    ),
  );
}

class PaperMood extends StatelessWidget {
  const PaperMood(this.mood, {super.key, this.detail = false});
  final Mood mood;
  final bool detail;
  @override
  Widget build(BuildContext context) {
    final icon = switch (mood) {
      Mood.great => detail ? 'detailGreat' : 'smallGreat',
      Mood.good => 'smallGood',
      Mood.okay => 'smallOkay',
      _ => mood.name,
    };
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: T.xs,
      children: [
        SizedBox.square(
          dimension: T.smallFace,
          child: FittedBox(child: DaybookIcon(icon, color: T.black)),
        ),
        Text(
          context.moodName(mood),
          style: context.paper(context.type.labelMedium),
        ),
      ],
    );
  }
}

class EntryImage extends StatelessWidget {
  const EntryImage(this.bytes, {super.key});
  final Uint8List bytes;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(T.note),
    child: Image.memory(
      bytes,
      semanticLabel: context.strings.entryPhoto,
      cacheWidth:
          (MediaQuery.sizeOf(context).width *
                  MediaQuery.devicePixelRatioOf(context))
              .round(),
      height: T.photoHeight,
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Text(context.strings.photoError),
    ),
  );
}

class LoadProblem extends StatelessWidget {
  const LoadProblem(this.retry, {super.key});
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(T.edge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(context.strings.readError, textAlign: TextAlign.center),
          ),
          TextButton(onPressed: retry, child: Text(context.strings.retry)),
        ],
      ),
    ),
  );
}

class NoteSkeleton extends StatelessWidget {
  const NoteSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: context.strings.loadingJournal,
    liveRegion: true,
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.all(T.edge),
      child: Container(
        height: T.editorHeight,
        decoration: BoxDecoration(
          color: context.tokens.surface,
          borderRadius: BorderRadius.circular(T.note),
        ),
      ),
    ),
  );
}

Future<bool> confirmRemoval(BuildContext context, String title) async {
  final s = context.strings;
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(s.confirmDelete),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.delete),
            ),
          ],
        ),
      ) ??
      false;
}
