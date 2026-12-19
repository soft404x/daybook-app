import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../app/theme/daybook.dart';
import '../../core/db/database.dart';
import 'journal_ui.dart';
import 'notes.dart';

class EntryCard extends StatelessWidget {
  const EntryCard(this.entry, this.today, {super.key});
  final Entry entry;
  final DateTime today;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final date = entry.createdAt.toLocal();
    final time =
        (DateUtils.isSameDay(today, date)
                ? DateFormat.jm(s.localeName)
                : DateFormat.MMMd(s.localeName))
            .format(date);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.push(
          entry.draft ? '/write?id=${entry.id}' : '/entry/${entry.id}',
        ),
        child: StickyNote(
          color: entry.noteColor,
          inset: T.note,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.draft)
                Text(s.draft, style: context.paper(context.type.labelMedium)),
              Text(
                entry.title.trim().isEmpty ? s.untitled : entry.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.paper(context.type.titleSmall),
              ),
              if (entry.body.isNotEmpty) ...[
                const SizedBox(height: T.xs),
                Text(
                  entry.body,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: context.paper(context.type.bodySmall),
                ),
              ],
              const SizedBox(height: T.md),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: T.md),
                child: Wrap(
                  spacing: T.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (entry.mood != null) PaperMood(entry.mood!),
                    Text(time, style: context.paper(context.type.labelMedium)),
                  ],
                ),
              ),
              const SizedBox(height: T.sm),
            ],
          ),
        ),
      ),
    );
  }
}
