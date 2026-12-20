import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/db/database.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../data/reflection_service.dart';
import '../domain/reflection_engine.dart';

class ReflectionCard extends StatefulWidget {
  const ReflectionCard(this.entry, {super.key, this.onResult});
  final Entry entry;
  final ValueChanged<String>? onResult;
  @override
  State<ReflectionCard> createState() => _ReflectionCardState();
}

class _ReflectionCardState extends State<ReflectionCard> {
  late final service = context.read<ReflectionService>();
  late Future<EntryReflection> result = load();
  bool added = false, adding = false;
  Future<EntryReflection> load() async {
    final e = widget.entry;
    if (e.aiReflection?.isNotEmpty == true && !danger(content(e))) {
      return EntryReflection.decode(e.aiReflection!);
    }
    final answer = await service.engine.reflectOnEntry(e);
    if (!mounted) return answer;
    if (widget.onResult != null) {
      widget.onResult!(answer.encode());
    } else {
      await service.journal.storeReflection(e, answer.encode());
    }
    return answer;
  }

  Future<void> add(String action) async {
    setState(() => adding = true);
    try {
      await service.store.planOnce(
        action,
        source: widget.entry.id > 0 ? widget.entry.id : null,
      );
      if (mounted) setState(() => added = true);
    } catch (_) {
      if (mounted) context.message(context.strings.writeError);
    } finally {
      if (mounted) setState(() => adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Container(
      margin: const EdgeInsets.only(top: T.edge),
      padding: const EdgeInsets.all(T.edge),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(T.card),
        border: Border.all(color: context.tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: T.xs,
            children: [
              const DaybookIcon('detailSpark'),
              Text(s.onDevice, style: context.type.titleSmall),
            ],
          ),
          const SizedBox(height: T.sm),
          FutureBuilder(
            future: result,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return LoadProblem(() => setState(() => result = load()));
              }
              final value = snapshot.data;
              if (value == null) return const LinearProgressIndicator();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value.body),
                  if (value.action.isNotEmpty) ...[
                    const SizedBox(height: T.md),
                    Text(value.action, style: context.type.titleSmall),
                    TextButton(
                      onPressed: added || adding
                          ? null
                          : () => add(value.action),
                      child: Text(added ? s.planned : s.planAdd),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
