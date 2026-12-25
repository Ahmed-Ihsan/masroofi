import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/currency.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../data/settings_repository.dart';
import '../../domain/models.dart';
import '../../ui/app_screen.dart';
import '../../ui/page_header.dart';
import '../../ui/segmented_choice.dart';
import '../../ui/settings_row.dart';
import '../../ui/surface_card.dart';
import '../../ui/toast.dart';
import 'choice_sheet.dart';
import 'delete_data_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AppScreen(
      gap: 18,
      header: SubHeader(l.settings),
      slivers: [
        for (final (title, rows) in [
          (
            l.money,
            [
              SettingsRow(
                icon: 'target',
                label: l.budgets,
                onTap: () => context.push<void>('/budgets'),
              ),
              SettingsRow(
                icon: 'tag',
                label: l.categories,
                onTap: () => context.push<void>('/categories'),
              ),
              const _CurrencyRow(),
            ],
          ),
          (
            l.appearance,
            const [_ThemeChoice(), _LanguageRow(), _WeekStartRow()],
          ),
          (l.security, const [LockSettingRow()]),
          (
            l.data,
            [
              SettingsRow(
                icon: 'trash',
                label: l.deleteAll,
                color: context.tokens.danger,
                isLast: true,
                onTap: () => showDeleteDataSheet(context),
              ),
            ],
          ),
          (
            l.about,
            [
              SettingsRow(
                icon: 'shield',
                label: l.privacy,
                onTap: () => context.push<void>('/privacy'),
              ),
              SettingsRow(
                icon: 'info',
                label: l.version,
                value: ref.watch(appVersionProvider).value ?? '',
                isLast: true,
              ),
            ],
          ),
        ])
          SliverToBoxAdapter(child: _Section(title, rows)),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.rows);

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: appText(14, 22, FontWeight.w500, context.tokens.ink2),
          ),
        ),
      ),
      SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    ],
  );
}

/// Runs [change], and says so when it cannot be saved.
Future<void> _save(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(SettingsRepository) change,
) async {
  final failed = context.l10n.saveFailed;
  final overlay = Overlay.of(context, rootOverlay: true);
  try {
    await change(ref.read(settingsRepositoryProvider));
  } catch (error, stack) {
    reportError(error, stack, 'while saving a setting');
    if (overlay.mounted) showToastIn(overlay, failed, icon: 'alert');
  }
}

class _CurrencyRow extends ConsumerWidget {
  const _CurrencyRow();

  Future<void> _choose(BuildContext context, WidgetRef ref, String? now) async {
    final chosen = await showCurrencySheet(context, selected: now);
    if (chosen == null || chosen.code == now || !context.mounted) return;
    await _save(context, ref, (settings) => settings.setCurrency(chosen));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    // Null for a moment after all data is deleted.
    final code = ref.watch(
      currentSettingsProvider.select((s) => s.currencyCode),
    );
    final canChange = ref.watch(canChangeCurrencyProvider).value ?? false;
    return SettingsRow(
      icon: 'coins',
      label: l.currency,
      hint: canChange ? null : l.currencyLocked,
      value: code == null ? '' : _name(currencyByCode(code), l),
      isLast: true,
      onTap: canChange ? () => _choose(context, ref, code) : null,
    );
  }

  String _name(Currency currency, AppLocalizations l) =>
      l.localeName == 'ar' ? currency.nameAr : currency.nameEn;
}

class _ThemeChoice extends ConsumerWidget {
  const _ThemeChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tokens.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            // The name of the group of options says it too.
            ExcludeSemantics(
              child: Text(
                l.theme,
                style: appText(16, 25, FontWeight.w500, tokens.ink),
              ),
            ),
            SegmentedChoice.onCard(
              label: l.theme,
              options: [
                (AppThemeMode.system, l.themeSystem),
                (AppThemeMode.light, l.themeLight),
                (AppThemeMode.dark, l.themeDark),
              ],
              icons: const ['phone', 'sun', 'moon'],
              flexes: const [3, 2, 2],
              selected: ref.watch(
                currentSettingsProvider.select((s) => s.theme),
              ),
              onChanged: (theme) => _save(
                context,
                ref,
                (settings) => settings.update((s) => s.copyWith(theme: theme)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends ConsumerWidget {
  const _LanguageRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final languages = [('ar', l.languageArabic), ('en', l.languageEnglish)];
    return SettingsRow(
      icon: 'globe',
      label: l.languageGroup,
      value: languages.firstWhere((one) => one.$1 == l.localeName).$2,
      onTap: () async {
        final chosen = await showChoiceSheet(
          context,
          title: l.languageGroup,
          options: languages,
          selected: l.localeName,
        );
        if (chosen == null || !context.mounted) return;
        await _save(
          context,
          ref,
          (settings) =>
              settings.update((s) => s.copyWith(language: () => chosen)),
        );
      },
    );
  }
}

class _WeekStartRow extends ConsumerWidget {
  const _WeekStartRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final day = ref.watch(currentSettingsProvider.select((s) => s.weekStart));
    String name(WeekStart day) => switch (day) {
      WeekStart.saturday => l.saturday,
      WeekStart.sunday => l.sunday,
      WeekStart.monday => l.monday,
    };
    return SettingsRow(
      icon: 'week',
      label: l.weekStart,
      value: name(day),
      isLast: true,
      onTap: () async {
        final chosen = await showChoiceSheet(
          context,
          title: l.weekStart,
          options: [for (final day in WeekStart.values) (day, name(day))],
          selected: day,
        );
        if (chosen == null || !context.mounted) return;
        await _save(
          context,
          ref,
          (settings) => settings.update((s) => s.copyWith(weekStart: chosen)),
        );
      },
    );
  }
}

/// Turns the lock of the app on and off. Always off until the lock is built.
class LockSettingRow extends StatelessWidget {
  const LockSettingRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return MergeSemantics(
      child: Semantics(
        enabled: false,
        toggled: false,
        child: SettingsRow(
          icon: 'finger',
          label: l.appLock,
          hint: l.appLockHint,
          trailing: const _Toggle(),
          isLast: true,
        ),
      ),
    );
  }
}

/// A switch that is off.
class _Toggle extends StatelessWidget {
  const _Toggle();

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 0.45,
    child: Container(
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(4),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: context.tokens.s2,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: context.tokens.ink2,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}
