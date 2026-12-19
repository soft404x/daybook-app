import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/widgets/journal_ui.dart';

class InsightPanel extends StatelessWidget {
  const InsightPanel({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });
  final String title;
  final String? subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: T.edge, vertical: T.note),
    decoration: BoxDecoration(
      border: Border.all(color: context.tokens.line),
      borderRadius: BorderRadius.circular(T.card),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: T.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: context.type.titleSmall),
            if (subtitle != null)
              Text(
                subtitle!,
                style: context.type.bodySmall!.copyWith(
                  color: context.tokens.muted,
                ),
              ),
          ],
        ),
        const SizedBox(height: T.sm),
        child,
      ],
    ),
  );
}
