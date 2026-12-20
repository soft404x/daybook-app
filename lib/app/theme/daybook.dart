import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../shared/models/note.dart';
import '../l10n/strings.dart';

extension DaybookContext on BuildContext {
  DaybookTokens get tokens => Theme.of(this).extension<DaybookTokens>()!;
  Strings get strings => Strings.of(this);
  TextTheme get type => Theme.of(this).textTheme;
}

@immutable
class DaybookTokens extends ThemeExtension<DaybookTokens> {
  const DaybookTokens(
    this.ink,
    this.muted,
    this.line,
    this.surface,
    this.background,
  );
  final Color ink, muted, line, surface, background;
  static const black = Color(0xff111113), white = Color(0xffffffff);
  static const light = DaybookTokens(
    black,
    Color(0xff5f636b),
    Color(0xffe6e6ea),
    Color(0xfff3f3f5),
    white,
  );
  static const dark = DaybookTokens(
    white,
    Color(0xffbfc1ca),
    Color(0xff46464e),
    Color(0xff25252b),
    black,
  );
  static const xs = 4.0, sm = 8.0, md = 12.0, edge = 16.0, lg = 24.0, xl = 32.0;
  static const note = 14.0, card = 20.0, pill = 999.0, fab = 18.0, fold = 26.0;
  static const target = 48.0,
      row = 56.0,
      tile = 60.0,
      swatch = 28.0,
      ring = 36.0,
      stroke = 2.0;
  static const gap = 10.0,
      pageFold = 34.0,
      pageInset = 18.0,
      editorHeight = 210.0,
      photoHeight = 240.0,
      toolbar = 60.0,
      smallFace = 18.0,
      bottomSpace = 96.0;
  static const dayCircle = 38.0,
      folderHeight = 118.0,
      dash = 6.0,
      dayText = 14.0;
  static const heat = [
    Color(0xfff0f0f3),
    Color(0xffe3d9fc),
    Color(0xffcdbbfa),
    Color(0xffa98bf5),
    Color(0xff6b2fe6),
  ];
  static const plotHeight = 108.0,
      pointRadius = 7.0,
      pointBorder = 1.6,
      cellGap = 5.0,
      cellRadius = 6.0,
      chartMargin = 21.0,
      plotLabel = 22.0;
  static const keySize = 76.0,
      lockHero = 72.0,
      heroHeight = 270.0,
      heroWidth = 342.0,
      heroNote = 160.0,
      heroFront = 200.0;
  static const chip = Color(0xafffffff);
  static const navHeight = 30.0, navGap = 3.0, navBottom = 20.0;
  static const shadow = BoxShadow(
    color: Color(0x23000000),
    offset: Offset(0, 1),
    blurRadius: 1,
  );
  static const layers = [-3 * math.pi / 180, 2 * math.pi / 180];
  static const papers = {
    NoteColor.grey: (Color(0xffededf0), Color(0xffa7abb4)),
    NoteColor.pink: (Color(0xfff7b4ef), Color(0xffc21cab)),
    NoteColor.purple: (Color(0xffbba5f8), Color(0xff6b2fe6)),
    NoteColor.yellow: (Color(0xfffce5a2), Color(0xffe8b400)),
    NoteColor.mint: (Color(0xffbdebd2), Color(0xff1b9a5e)),
    NoteColor.blue: (Color(0xffb6dcf8), Color(0xff1b78c9)),
  };
  @override
  DaybookTokens copyWith({
    Color? ink,
    Color? muted,
    Color? line,
    Color? surface,
    Color? background,
  }) => DaybookTokens(
    ink ?? this.ink,
    muted ?? this.muted,
    line ?? this.line,
    surface ?? this.surface,
    background ?? this.background,
  );
  @override
  DaybookTokens lerp(DaybookTokens? other, double t) {
    if (other == null) return this;
    Color blend(Color a, Color b) => Color.lerp(a, b, t)!;
    return DaybookTokens(
      blend(ink, other.ink),
      blend(muted, other.muted),
      blend(line, other.line),
      blend(surface, other.surface),
      blend(background, other.background),
    );
  }
}

ThemeData daybookTheme(Brightness brightness) {
  const black = DaybookTokens.black, white = DaybookTokens.white;
  final t = brightness == Brightness.dark
      ? DaybookTokens.dark
      : DaybookTokens.light;
  final scheme = ColorScheme.fromSeed(seedColor: black, brightness: brightness)
      .copyWith(
        primary: t.ink,
        onPrimary: t.background,
        surface: t.background,
        onSurface: t.ink,
        onSurfaceVariant: t.muted,
        outlineVariant: t.line,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    fontFamilyFallback: const ['Noto Sans Khmer'],
  );
  TextStyle style(double size, [FontWeight weight = FontWeight.w400]) =>
      TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: const ['Noto Sans Khmer'],
        fontSize: size,
        fontWeight: weight,
        color: t.ink,
        height: 1.35,
      );
  return base.copyWith(
    extensions: [t],
    scaffoldBackgroundColor: t.background,
    textTheme: base.textTheme.copyWith(
      headlineSmall: style(24, FontWeight.w700),
      titleLarge: style(26, FontWeight.w700),
      headlineMedium: style(28, FontWeight.w700),
      titleMedium: style(17, FontWeight.w600),
      titleSmall: style(15, FontWeight.w600),
      bodyLarge: style(16),
      bodyMedium: style(15),
      bodySmall: style(13),
      labelMedium: style(12),
      labelSmall: style(11),
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    iconButtonTheme: const IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.square(DaybookTokens.target)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: black,
      foregroundColor: white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: brightness == Brightness.dark
            ? BorderSide(color: t.muted)
            : BorderSide.none,
        borderRadius: BorderRadius.circular(DaybookTokens.fab),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) &&
                !states.contains(WidgetState.disabled)
            ? t.background
            : white,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(0),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? t.line
            : states.contains(WidgetState.selected)
            ? t.ink
            : brightness == Brightness.dark
            ? const Color(0xff72727e)
            : const Color(0xffced0d7),
      ),
    ),
  );
}
