import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/theme/app_theme.dart';
import 'package:msrofy/core/theme/tokens.dart';
import 'package:msrofy/domain/models.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  final (light, dark) = x > y ? (x, y) : (y, x);
  return (light + 0.05) / (dark + 0.05);
}

final readable = greaterThanOrEqualTo(4.5);

void main() {
  for (final (name, t) in [
    ('dark', AppTokens.dark),
    ('light', AppTokens.light),
  ]) {
    group(name, () {
      test('text is readable on every surface', () {
        for (final bg in [t.bg, t.s1, t.s2, t.sheet]) {
          for (final fg in [
            t.ink,
            t.ink2,
            t.accent,
            t.income,
            t.warn,
            t.danger,
          ]) {
            expect(contrast(fg, bg), readable, reason: '$fg on $bg');
          }
        }
      });

      test('text is readable on filled shapes', () {
        expect(contrast(t.onLime, t.lime), readable);
        expect(contrast(t.onPill, t.pill), readable);
        expect(contrast(t.ink2, t.nav), readable);
        expect(contrast(t.onDangerButton, t.dangerButton), readable);
      });

      test('text is readable on the daily card in every state', () {
        for (final hero in [t.hero, t.heroOverDay, t.heroOverMonth]) {
          expect(contrast(hero.ink, hero.bg), readable);
          expect(contrast(hero.ink2, hero.bg), readable);
        }
      });

      test('icons are readable on every category colour', () {
        for (final color in CategoryColor.values) {
          expect(contrast(t.diskInk, t.category(color)), readable);
        }
      });

      test('selected days and dialog buttons are readable', () {
        final theme = appTheme(name == 'dark' ? .dark : .light);
        final day = theme.datePickerTheme;
        const selected = {WidgetState.selected};
        expect(
          contrast(
            day.dayForegroundColor!.resolve(selected)!,
            day.dayBackgroundColor!.resolve(selected)!,
          ),
          readable,
        );
        expect(
          contrast(day.todayForegroundColor!.resolve({})!, t.sheet),
          readable,
        );
        expect(contrast(theme.colorScheme.primary, t.sheet), readable);
        expect(
          contrast(theme.colorScheme.onPrimary, theme.colorScheme.primary),
          readable,
        );
      });
    });
  }

  test('text is readable across every wallet gradient', () {
    for (final color in WalletColor.values) {
      final gradient = AppTokens.wallet(color);
      expect(contrast(gradient.ink, gradient.start), readable);
      expect(contrast(gradient.ink, gradient.end), readable);
    }
  });

  test('each theme carries its own tokens and the app font', () {
    for (final (brightness, tokens) in [
      (Brightness.dark, AppTokens.dark),
      (Brightness.light, AppTokens.light),
    ]) {
      final theme = appTheme(brightness);
      expect(theme.brightness, brightness);
      expect(theme.extension<AppTokens>(), same(tokens));
      expect(theme.scaffoldBackgroundColor, tokens.bg);
      expect(theme.textTheme.bodyMedium!.fontFamily, 'IBMPlexSansArabic');
    }
  });
}
