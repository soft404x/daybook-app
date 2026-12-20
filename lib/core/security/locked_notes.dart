import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/daybook.dart';
import '../../features/settings/data/preferences.dart';
import '../../shared/widgets/journal_ui.dart';
import '../../shared/widgets/notes.dart';
import '../db/database.dart';
import 'auth_page.dart';
import 'vault.dart';

Vault vaultFor(BuildContext context, DaybookDatabase db) =>
    Vault(db, context.read<PreferencesCubit>().security);

Future<bool> confirmAction(
  BuildContext context,
  String action,
  String message,
) async {
  final s = context.strings;
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(action),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.continueAction),
            ),
          ],
        ),
      ) ??
      false;
}

Future<bool> approveLock(BuildContext context, String title) async {
  if (!await confirmAction(context, title, context.strings.lockInfo) ||
      !context.mounted) {
    return false;
  }
  return authenticate(context);
}

Future<void> lockItem(
  BuildContext context,
  DaybookDatabase db,
  int id, {
  bool folder = false,
  VoidCallback? done,
}) async {
  final s = context.strings;
  if (!await approveLock(context, folder ? s.lockFolder : s.entryLock) ||
      !context.mounted) {
    return;
  }
  final vault = vaultFor(context, db);
  try {
    if (folder) {
      await vault.setFolder(id, true);
    } else {
      await vault.setEntry(id, true);
    }
    if (context.mounted) done?.call();
  } catch (_) {
    if (context.mounted) context.message(s.securityError);
  }
}

Future<void> showPrivate(
  BuildContext context,
  DaybookDatabase db, {
  int? folder,
}) async {
  if (!await authenticate(context) || !context.mounted) return;
  final vault = vaultFor(context, db);
  final s = context.strings;
  try {
    final notes = await vault.readLocked(folder: folder);
    final title = folder == null ? s.locked : await vault.folderName(folder);
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (ctx) {
          Future<void> unlock(int? entry) async {
            if (!await confirmAction(
                  ctx,
                  entry == null ? s.unlockFolder : s.unlockEntry,
                  s.removeLockInfo,
                ) ||
                !ctx.mounted) {
              return;
            }
            try {
              if (entry == null) {
                await vault.setFolder(folder!, false);
              } else {
                await vault.setEntry(entry, false);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            } catch (_) {
              if (ctx.mounted) ctx.message(s.securityError);
            }
          }

          return Scaffold(
            appBar: AppBar(
              leading: JournalAction(
                'back',
                MaterialLocalizations.of(ctx).backButtonTooltip,
                () => Navigator.pop(ctx),
              ),
              title: Text(title),
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(T.edge),
                children: [
                  if (folder != null)
                    OutlinedButton(
                      onPressed: () => unlock(null),
                      child: Text(s.unlockFolder),
                    ),
                  if (notes.isEmpty) Text(s.emptyFolder),
                  for (final note in notes)
                    Padding(
                      padding: const EdgeInsets.only(top: T.edge),
                      child: StickyNote(
                        color: note.entry.noteColor,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ctx.dateLine(note.entry.createdAt),
                              style: ctx.paper(ctx.type.bodySmall),
                            ),
                            if (note.entry.draft) Text(s.draft),
                            Text(
                              note.entry.title,
                              style: ctx.paper(ctx.type.titleMedium),
                            ),
                            Text(note.entry.body),
                            if (note.photo != null) EntryImage(note.photo!),
                            if (note.tags.isNotEmpty)
                              Text(note.tags.map((t) => '#$t').join(' ')),
                            if (folder == null)
                              TextButton(
                                onPressed: () => unlock(note.entry.id),
                                child: Text(
                                  s.unlockEntry,
                                  style: ctx.paper(ctx.type.bodySmall),
                                ),
                              ),
                            const SizedBox(height: T.md),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  } catch (_) {
    if (context.mounted) context.message(s.securityError);
  }
}
