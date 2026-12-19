import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import 'entry_card.dart';
import 'journal_ui.dart';

class EntryGrid extends StatelessWidget {
  const EntryGrid(this.entries, {super.key});
  final List<Entry> entries;
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return SliverMasonryGrid.count(
      crossAxisCount: MediaQuery.textScalerOf(context).scale(T.edge) > T.lg
          ? 1
          : 2,
      mainAxisSpacing: T.md,
      crossAxisSpacing: T.md,
      childCount: entries.length,
      itemBuilder: (_, i) => EntryCard(entries[i], today),
    );
  }
}
