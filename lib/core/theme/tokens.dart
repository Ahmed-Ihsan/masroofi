import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';

/// Colours of the daily allowance card in one of its states.
final class HeroColors {
  const HeroColors({
    required this.bg,
    required this.ink,
    required this.ink2,
    required this.bar,
    required this.track,
    required this.fill,
    required this.dot,
  });

  final Color bg;
  final Color ink;
  final Color ink2;
  final Color bar;
  final Color track;
  final Color fill;
  final Color dot;
}

/// The background of a wallet card and the colour of the text on it.
final class WalletGradient {
  const WalletGradient(this.start, this.end, this.ink);

  final Color start;
  final Color end;
  final Color ink;
}

/// Every colour of the design, from `docs/design/source/lib.mjs`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens._({
    required this.bg,
    required this.glow,
    required this.s1,
    required this.s2,
    required this.line,
    required this.ink,
    required this.ink2,
    required this.lime,
    required this.onLime,
    required this.accent,
    required this.income,
    required this.warn,
    required this.danger,
    required this.pill,
    required this.onPill,
    required this.nav,
    required this.hero,
    required this.heroOverDay,
    required this.heroOverMonth,
    required this.dangerButton,
    required this.onDangerButton,
    required this.sheet,
    required this.sheetHandle,
    required this.sheetField,
    required this.shadow,
    required this._categories,
  });

  /// The page, and the glow at its top.
  final Color bg;
  final Color glow;

  /// The first and second surface levels, and the line between rows.
  final Color s1;
  final Color s2;
  final Color line;

  final Color ink;
  final Color ink2;

  /// For fills only: as text, it is unreadable on white. Use [accent] there.
  final Color lime;
  final Color onLime;
  final Color accent;

  final Color income;
  final Color warn;
  final Color danger;

  final Color pill;
  final Color onPill;
  final Color nav;

  final HeroColors hero;
  final HeroColors heroOverDay;
  final HeroColors heroOverMonth;

  final Color dangerButton;
  final Color onDangerButton;
  final Color sheet;
  final Color sheetHandle;

  /// A text field on a sheet.
  final Color sheetField;
  final BoxShadow shadow;

  final Map<CategoryColor, Color> _categories;

  /// Icons on a category colour.
  Color get diskInk => const Color(0xFF10140B);

  /// The empty part of the pill in the logo.
  Color get logoTrack => const Color(0xFF8FBE1C);

  /// Behind a bottom sheet.
  Color get scrim => const Color(0x9E080A06);

  Color get focus => const Color(0xFF6FA8FF);

  Color category(CategoryColor color) => _categories[color]!;

  static WalletGradient wallet(WalletColor color) => switch (color) {
    WalletColor.lime => const WalletGradient(
      Color(0xFFBFE85E),
      Color(0xFF84C23F),
      Color(0xFF14210A),
    ),
    WalletColor.sky => const WalletGradient(
      Color(0xFFD3E5FF),
      Color(0xFF9BBFF8),
      Color(0xFF0E1E3A),
    ),
    WalletColor.coal => const WalletGradient(
      Color(0xFF4C5446),
      Color(0xFF2B3027),
      Color(0xFFF6F8F0),
    ),
    WalletColor.coral => const WalletGradient(
      Color(0xFFFFC9B8),
      Color(0xFFFF9D86),
      Color(0xFF3A120A),
    ),
    WalletColor.violet => const WalletGradient(
      Color(0xFFE0D2FF),
      Color(0xFFB99FF6),
      Color(0xFF21123F),
    ),
    WalletColor.sand => const WalletGradient(
      Color(0xFFFBE6B0),
      Color(0xFFEFC563),
      Color(0xFF33230A),
    ),
  };

  static const dark = AppTokens._(
    bg: Color(0xFF141612),
    glow: Color(0xFF3B4C1C),
    s1: Color(0xFF1F231B),
    s2: Color(0xFF2C3126),
    line: Color(0xFF30362A),
    ink: Color(0xFFF4F6EE),
    ink2: Color(0xFFB4BBA9),
    lime: Color(0xFFC2F03C),
    onLime: Color(0xFF17200A),
    accent: Color(0xFFC2F03C),
    income: Color(0xFF7FE08A),
    warn: Color(0xFFFFB84D),
    danger: Color(0xFFFF8573),
    pill: Color(0xFFF4F6EE),
    onPill: Color(0xFF171B12),
    nav: Color(0xFF262B20),
    hero: HeroColors(
      bg: Color(0xFFC2F03C),
      ink: Color(0xFF17200A),
      ink2: Color(0xFF36461A),
      bar: Color(0xFF2A3A0F),
      track: Color(0xFFA3CF27),
      fill: Color(0xFF17200A),
      dot: Color(0xFF93BC1F),
    ),
    heroOverDay: HeroColors(
      bg: Color(0xFFFFB84D),
      ink: Color(0xFF2A1A00),
      ink2: Color(0xFF533600),
      bar: Color(0xFF4A3000),
      track: Color(0xFFE09A2E),
      fill: Color(0xFF2A1A00),
      dot: Color(0xFFD08C24),
    ),
    heroOverMonth: HeroColors(
      bg: Color(0xFFFF8573),
      ink: Color(0xFF2B0A05),
      ink2: Color(0xFF571A10),
      bar: Color(0xFF4C140B),
      track: Color(0xFFE06553),
      fill: Color(0xFF2B0A05),
      dot: Color(0xFFD45C4A),
    ),
    dangerButton: Color(0xFFFF8573),
    onDangerButton: Color(0xFF2B0A05),
    sheet: Color(0xFF1B1F17),
    sheetHandle: Color(0xFF4A5141),
    sheetField: Color(0xFF2C3126),
    shadow: BoxShadow(
      color: Color(0x73000000),
      offset: Offset(0, 12),
      blurRadius: 32,
    ),
    categories: {
      CategoryColor.blue: Color(0xFF338CED),
      CategoryColor.orange: Color(0xFFE76624),
      CategoryColor.aqua: Color(0xFF00A888),
      CategoryColor.yellow: Color(0xFFD28E05),
      CategoryColor.pink: Color(0xFFE24D8B),
      CategoryColor.green: Color(0xFF0AAC23),
      CategoryColor.violet: Color(0xFF9887EF),
      CategoryColor.red: Color(0xFFEB6263),
      CategoryColor.gray: Color(0xFF8A9180),
    },
  );

  static const light = AppTokens._(
    bg: Color(0xFFEFF2E9),
    glow: Color(0xFFD3E8A6),
    s1: Color(0xFFFFFFFF),
    s2: Color(0xFFE2E8D8),
    line: Color(0xFFE3E8DB),
    ink: Color(0xFF171C12),
    ink2: Color(0xFF566049),
    lime: Color(0xFFBDEB3A),
    onLime: Color(0xFF17200A),
    accent: Color(0xFF3F6212),
    income: Color(0xFF1A6E2D),
    warn: Color(0xFF8C5200),
    danger: Color(0xFFB02E1C),
    pill: Color(0xFF1F2D14),
    onPill: Color(0xFFF4F6EE),
    nav: Color(0xFFFFFFFF),
    hero: HeroColors(
      bg: Color(0xFF1F2D14),
      ink: Color(0xFFF4F8E9),
      ink2: Color(0xFFBFCCA9),
      bar: Color(0xFFC2F03C),
      track: Color(0xFF41552B),
      fill: Color(0xFFC2F03C),
      dot: Color(0xFF54693B),
    ),
    heroOverDay: HeroColors(
      bg: Color(0xFF5C3B00),
      ink: Color(0xFFFFF4DF),
      ink2: Color(0xFFEED3A3),
      bar: Color(0xFFFFC766),
      track: Color(0xFF80570F),
      fill: Color(0xFFFFC766),
      dot: Color(0xFF8F6722),
    ),
    heroOverMonth: HeroColors(
      bg: Color(0xFF7A2115),
      ink: Color(0xFFFFF0EC),
      ink2: Color(0xFFF5C6BC),
      bar: Color(0xFFFFA898),
      track: Color(0xFF9C3A2C),
      fill: Color(0xFFFFA898),
      dot: Color(0xFFA84A3B),
    ),
    dangerButton: Color(0xFFB9321F),
    onDangerButton: Color(0xFFFFFFFF),
    sheet: Color(0xFFEFF2E9),
    sheetHandle: Color(0xFFB9C2AA),
    sheetField: Color(0xFFFFFFFF),
    shadow: BoxShadow(
      color: Color(0x29283814),
      offset: Offset(0, 12),
      blurRadius: 32,
    ),
    categories: {
      CategoryColor.blue: Color(0xFF257DE0),
      CategoryColor.orange: Color(0xFFF47230),
      CategoryColor.aqua: Color(0xFF00B894),
      CategoryColor.yellow: Color(0xFFF2A600),
      CategoryColor.pink: Color(0xFFEE7FAC),
      CategoryColor.green: Color(0xFF3AA64A),
      CategoryColor.violet: Color(0xFF8F78EE),
      CategoryColor.red: Color(0xFFEC5A5B),
      CategoryColor.gray: Color(0xFF98A08C),
    },
  );

  @override
  AppTokens copyWith() => this;

  /// The two themes switch at once: there is nothing in between to show.
  @override
  AppTokens lerp(AppTokens? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
