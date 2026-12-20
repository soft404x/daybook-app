import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/daybook.dart';
import '../models/note.dart';

class StickyNote extends StatelessWidget {
  const StickyNote({
    super.key,
    required this.color,
    required this.child,
    this.inset = DaybookTokens.md,
    this.foldSize = DaybookTokens.fold,
  });
  final NoteColor color;
  final Widget child;
  final double inset, foldSize;
  @override
  Widget build(BuildContext context) {
    final (paper, fold) = DaybookTokens.papers[color]!;
    return PhysicalShape(
      clipper: _Corner(foldSize),
      color: paper,
      clipBehavior: Clip.antiAlias,
      elevation: DaybookTokens.shadow.blurRadius,
      shadowColor: DaybookTokens.shadow.color,
      child: CustomPaint(
        foregroundPainter: _Fold(foldSize, fold),
        child: Padding(
          padding: EdgeInsets.all(inset),
          child: DefaultTextStyle(
            style: context.type.bodyMedium!.copyWith(
              color: DaybookTokens.black,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

double _cut(Size size, double fold) => fold.clamp(0.0, size.shortestSide / 2);

class _Corner extends CustomClipper<Path> {
  const _Corner(this.fold);
  final double fold;
  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height, d = _cut(size, fold);
    final r = math.min(DaybookTokens.note, size.shortestSide / 2);
    return Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h - d)
      ..lineTo(w - d, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(_Corner old) => old.fold != fold;
}

class _Fold extends CustomPainter {
  const _Fold(this.fold, this.color);
  final double fold;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, d = _cut(size, fold);
    canvas.drawPath(
      Path()
        ..moveTo(w - d, h - d)
        ..lineTo(w, h - d)
        ..lineTo(w - d, h)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Fold old) => fold != old.fold || color != old.color;
}

class StackedNote extends StatelessWidget {
  const StackedNote({
    super.key,
    required this.color,
    required this.child,
    this.inset = DaybookTokens.md,
    this.foldSize = DaybookTokens.fold,
  });
  final double inset, foldSize;
  final NoteColor color;
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      for (final angle in DaybookTokens.layers)
        Positioned.fill(
          child: Transform.rotate(
            angle: angle,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: DaybookTokens.papers[color]!.$1.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(DaybookTokens.note),
              ),
            ),
          ),
        ),
      StickyNote(color: color, inset: inset, foldSize: foldSize, child: child),
    ],
  );
}

class StatNote extends StatelessWidget {
  const StatNote({
    super.key,
    required this.color,
    required this.value,
    required this.label,
  });
  final NoteColor color;
  final String value, label;
  @override
  Widget build(BuildContext context) => StickyNote(
    color: color,
    foldSize: DaybookTokens.card,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: context.type.headlineMedium!.copyWith(
            color: DaybookTokens.black,
          ),
        ),
        Text(
          label,
          style: context.type.labelMedium!.copyWith(color: DaybookTokens.black),
        ),
        const SizedBox(height: DaybookTokens.sm),
      ],
    ),
  );
}
