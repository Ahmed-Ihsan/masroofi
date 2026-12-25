import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

const appFontFamily = 'IBMPlexSansArabic';

/// A text style with the size and line height, in pixels, of the design.
TextStyle appText(
  double size,
  double lineHeight, [
  FontWeight weight = FontWeight.w400,
  Color? color,
]) => TextStyle(
  fontSize: size,
  height: lineHeight / size,
  leadingDistribution: TextLeadingDistribution.even,
  fontWeight: weight,
  color: color,
);

ThemeData appTheme(Brightness brightness) {
  final tokens = switch (brightness) {
    Brightness.dark => AppTokens.dark,
    Brightness.light => AppTokens.light,
  };
  final onAccent = brightness == Brightness.dark ? tokens.onLime : tokens.s1;

  return ThemeData(
    brightness: brightness,
    fontFamily: appFontFamily,
    scaffoldBackgroundColor: tokens.bg,
    focusColor: tokens.focus.withValues(alpha: 0.3),
    // Dialogs and pickers take their colours from here. The accent is primary
    // because their buttons use it as a text colour.
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: onAccent,
      secondary: tokens.lime,
      onSecondary: tokens.onLime,
      error: tokens.danger,
      onError: tokens.bg,
      surface: tokens.bg,
      onSurface: tokens.ink,
      onSurfaceVariant: tokens.ink2,
      surfaceContainerLow: tokens.sheet,
      surfaceContainer: tokens.sheet,
      surfaceContainerHigh: tokens.sheet,
      surfaceContainerHighest: tokens.s2,
      outline: tokens.ink2,
      outlineVariant: tokens.line,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: tokens.accent,
      selectionHandleColor: tokens.accent,
      selectionColor: tokens.focus.withValues(alpha: 0.4),
    ),
    datePickerTheme: _datePickerTheme(tokens),
    extensions: [tokens],
  );
}

DatePickerThemeData _datePickerTheme(AppTokens tokens) {
  WidgetStateProperty<Color?> whenSelected(Color selected, Color? otherwise) =>
      WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? selected : otherwise,
      );

  final background = whenSelected(tokens.lime, null);
  return DatePickerThemeData(
    backgroundColor: tokens.sheet,
    headerForegroundColor: tokens.ink,
    dayForegroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return tokens.onLime;
      if (states.contains(WidgetState.disabled)) {
        return tokens.ink2.withValues(alpha: 0.5);
      }
      return tokens.ink;
    }),
    dayBackgroundColor: background,
    todayForegroundColor: whenSelected(tokens.onLime, tokens.accent),
    todayBackgroundColor: background,
    todayBorder: BorderSide(color: tokens.accent),
    // Between the two ends of a range, which are lime.
    rangeSelectionBackgroundColor: tokens.s2,
  );
}
