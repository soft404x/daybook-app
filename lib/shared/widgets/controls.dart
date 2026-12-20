import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/daybook.dart';
import '../models/note.dart';

class DaybookIcon extends StatelessWidget {
  const DaybookIcon(this.name, {super.key, this.color});
  final String name;
  final Color? color;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/$name.svg',
    excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(color ?? context.tokens.ink, BlendMode.srcIn),
  );
}

class MoodFace extends StatelessWidget {
  const MoodFace(this.level, {super.key, this.color});
  final Mood level;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final label = switch (level) {
      Mood.great => s.great,
      Mood.good => s.good,
      Mood.okay => s.okay,
      Mood.low => s.low,
      Mood.rough => s.rough,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DaybookIcon(level.name, color: color),
        const SizedBox(height: DaybookTokens.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: context.type.labelSmall!.copyWith(
            color: color ?? context.tokens.muted,
          ),
        ),
      ],
    );
  }
}

class MoodPicker extends StatelessWidget {
  const MoodPicker({super.key, required this.value, required this.onChanged});
  final Mood? value;
  final ValueChanged<Mood>? onChanged;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaled =
          MediaQuery.textScalerOf(context)
              .scale(context.type.labelSmall!.fontSize!) /
          context.type.labelSmall!.fontSize!;
      final width = (DaybookTokens.tile * scaled).clamp(
        DaybookTokens.target,
        box.maxWidth,
      );
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: DaybookTokens.sm,
        children: [
          for (final level in Mood.values)
            Semantics(
              button: true,
              selected: level == value,
              enabled: onChanged != null,
              child: InkWell(
                onTap: onChanged == null ? null : () => onChanged!(level),
                borderRadius: BorderRadius.circular(DaybookTokens.card),
                child: Container(
                  width: width,
                  constraints: const BoxConstraints(
                    minHeight: DaybookTokens.tile,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(DaybookTokens.xs),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(DaybookTokens.card),
                    color: level == value
                        ? DaybookTokens.papers[level.color]!.$1
                        : context.tokens.surface,
                    border: level == value
                        ? Border.all(
                            width: DaybookTokens.stroke,
                            color: DaybookTokens.black,
                          )
                        : null,
                  ),
                  child: MoodFace(
                    level,
                    color: level == value ? DaybookTokens.black : null,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class NoteColorPicker extends StatelessWidget {
  const NoteColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final NoteColor value;
  final ValueChanged<NoteColor>? onChanged;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final labels = {
      NoteColor.yellow: s.yellow,
      NoteColor.pink: s.pink,
      NoteColor.purple: s.purple,
      NoteColor.mint: s.mint,
      NoteColor.blue: s.blue,
      NoteColor.grey: s.grey,
    };
    return Wrap(
      children: [
        for (final c in NoteColor.values)
          Semantics(
            button: true,
            label: labels[c],
            selected: c == value,
            enabled: onChanged != null,
            child: InkResponse(
              onTap: onChanged == null ? null : () => onChanged!(c),
              child: SizedBox.square(
                dimension: DaybookTokens.target,
                child: Center(
                  child: Container(
                    width: DaybookTokens.ring,
                    height: DaybookTokens.ring,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: c == value
                          ? Border.all(
                              color: context.tokens.ink,
                              width: DaybookTokens.stroke,
                            )
                          : null,
                    ),
                    child: Container(
                      width: DaybookTokens.swatch,
                      height: DaybookTokens.swatch,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DaybookTokens.papers[c]!.$1,
                        border: Border.all(
                          color: context.tokens.ink.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DaybookTokens.md,
        vertical: DaybookTokens.sm,
      ),
      decoration: BoxDecoration(
        color: context.tokens.surface,
        borderRadius: BorderRadius.circular(DaybookTokens.pill),
      ),
      child: Text(label, style: context.type.bodySmall),
    );
    return onTap == null
        ? chip
        : Semantics(
            button: true,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: DaybookTokens.target,
                  minWidth: DaybookTokens.target,
                ),
                child: Center(widthFactor: 1, child: chip),
              ),
            ),
          );
  }
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Material(
    color: context.tokens.surface,
    borderRadius: BorderRadius.circular(DaybookTokens.card),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final String icon, title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DaybookTokens.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DaybookTokens.note,
          vertical: DaybookTokens.xs,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: DaybookTokens.ring / 2,
              backgroundColor: context.tokens.background,
              child: DaybookIcon(icon),
            ),
            const SizedBox(width: DaybookTokens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.type.bodyMedium),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: context.type.labelMedium!.copyWith(
                        color: context.tokens.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              if (trailing is Switch)
                Semantics(label: title, child: trailing!)
              else
                trailing!
            else if (onTap != null)
              FlipDirection(
                child: DaybookIcon('next', color: context.tokens.muted),
              ),
          ],
        ),
      ),
    ),
  );
}

class FlipDirection extends StatelessWidget {
  const FlipDirection({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Transform.flip(
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: child,
  );
}
