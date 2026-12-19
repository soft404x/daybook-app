import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../data/collection_repository.dart';

Future<void> editFolder(
  BuildContext context,
  CollectionRepository repository, [
  Collection? folder,
]) async {
  final s = context.strings;
  var name = folder?.name ?? '';
  var color = folder?.color ?? NoteColor.yellow;
  String? error;
  var busy = false;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) {
        Future<void> submit() async {
          update(() {
            busy = true;
            error = null;
          });
          try {
            final folders = await repository.list();
            if (folders.any(
              (f) =>
                  f.id != folder?.id &&
                  f.name.toLowerCase() == name.trim().toLowerCase(),
            )) {
              if (ctx.mounted) {
                update(() {
                  busy = false;
                  error = s.duplicateFolder;
                });
              }
              return;
            }
            if (folder == null) {
              await repository.create(name, color);
            } else {
              await repository.edit(folder.id, name, color);
            }
            if (ctx.mounted) Navigator.pop(ctx);
          } catch (_) {
            if (ctx.mounted) {
              update(() {
                busy = false;
                error = s.writeError;
              });
            }
          }
        }

        return AlertDialog(
          scrollable: true,
          title: Text(folder == null ? s.newFolder : s.editFolder),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                autofocus: true,
                enabled: !busy,
                maxLength: 64,
                decoration: InputDecoration(
                  labelText: s.folderName,
                  errorText: error,
                ),
                onChanged: (v) => update(() {
                  name = v;
                  error = null;
                }),
              ),
              NoteColorPicker(
                value: color,
                onChanged: busy ? null : (v) => update(() => color = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: busy || name.trim().isEmpty ? null : submit,
              child: Text(s.save),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> deleteFolder(
  BuildContext context,
  CollectionRepository repository,
  Collection folder,
) async {
  final s = context.strings;
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(s.deleteFolder),
      content: Text(s.keepEntries),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(s.delete),
        ),
      ],
    ),
  );
  if (confirm != true) return;
  try {
    await repository.delete(folder.id);
  } catch (_) {
    if (context.mounted) context.message(s.writeError);
  }
}

Future<void> moveEntry(
  BuildContext context,
  CollectionRepository repository,
  Entry entry,
) async {
  final s = context.strings;
  try {
    final folders = await repository.list();
    if (!context.mounted) return;
    final choice = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: Text(s.move, style: context.type.titleMedium)),
            ListTile(
              title: Text(s.unfiled),
              selected: entry.collectionId == null,
              onTap: () => Navigator.pop(ctx, 0),
            ),
            for (final folder in folders.where((f) => !f.isLocked))
              ListTile(
                title: Text(folder.name),
                selected: folder.id == entry.collectionId,
                onTap: () => Navigator.pop(ctx, folder.id),
              ),
            ListTile(
              title: Text(s.newFolder),
              onTap: () => Navigator.pop(ctx, -1),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == -1) {
      await editFolder(context, repository);
      if (context.mounted) await moveEntry(context, repository, entry);
      return;
    }
    await repository.move(entry.id, choice == 0 ? null : choice);
  } catch (_) {
    if (context.mounted) context.message(s.writeError);
  }
}
