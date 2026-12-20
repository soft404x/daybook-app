import '../../../core/security/locked_notes.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/notes.dart';
import 'collections_cubit.dart';
import 'folder_actions.dart';

class FolderGrid extends StatelessWidget {
  const FolderGrid(this.state, {super.key});
  final LibraryState state;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionsCubit>();
    final scale = MediaQuery.textScalerOf(context).scale(T.edge) / T.edge;
    final s = context.strings;
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: scale > 1.4 ? 1 : 2,
        mainAxisSpacing: T.pageInset,
        crossAxisSpacing: T.edge,
        mainAxisExtent: T.folderHeight * scale.clamp(1, 3),
      ),
      itemCount: state.folders.length + (state.browsing ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == state.folders.length) {
          return Semantics(
            button: true,
            child: InkWell(
              onTap: () => editFolder(context, cubit.repository),
              child: Padding(
                padding: const EdgeInsets.all(T.xs),
                child: CustomPaint(
                  painter: _Dash(context.tokens.muted),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DaybookIcon('newFolder', color: context.tokens.muted),
                      const SizedBox(height: T.xs),
                      Text(
                        s.newFolder,
                        textAlign: TextAlign.center,
                        style: context.type.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        final folder = state.folders[i];
        return _Folder(folder, state.counts[folder.id] ?? 0);
      },
    );
  }
}

class _Folder extends StatelessWidget {
  const _Folder(this.folder, this.count);
  final Collection folder;
  final int count;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () {
          if (folder.isLocked) {
            showPrivate(
              context,
              context.read<CollectionsCubit>().repository.db,
              folder: folder.id,
            );
          } else {
            context.read<CollectionsCubit>().open(folder);
          }
        },
        child: StackedNote(
          color: folder.isLocked ? NoteColor.grey : folder.color,
          child: Padding(
            padding: const EdgeInsets.all(T.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (folder.isLocked)
                  const DaybookIcon('folderLock', color: T.black),
                const Spacer(),
                Text(
                  folder.isLocked ? s.locked : folder.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.paper(context.type.titleMedium),
                ),
                if (!folder.isLocked)
                  Text(
                    s.entryCount(count),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.paper(context.type.bodySmall),
                  ),
                const SizedBox(height: T.xs),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dash extends CustomPainter {
  const _Dash(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(T.card),
        ),
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = T.stroke
      ..color = color;
    for (final contour in path.computeMetrics()) {
      for (double d = 0; d < contour.length; d += T.dash + T.xs) {
        canvas.drawPath(contour.extractPath(d, d + T.dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dash old) => color != old.color;
}
