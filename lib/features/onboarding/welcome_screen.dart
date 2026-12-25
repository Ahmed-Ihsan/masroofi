import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_logo.dart';
import '../../ui/app_screen.dart';
import '../../ui/pressable.dart';

/// The first page of a new app: what it does, and its language.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ink2 = context.tokens.ink2;

    Widget language(String code, String name) => Expanded(
      child: _LanguageButton(
        name,
        selected: l.localeName == code,
        onTap: () => ref
            .read(settingsRepositoryProvider)
            .update((s) => s.copyWith(language: () => code)),
      ),
    );

    return AppScreen(
      slivers: [
        // In the middle of the page, or as tall as it needs with large text.
        SliverLayoutBuilder(
          builder: (_, constraints) => SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: max(
                  0,
                  constraints.viewportMainAxisExtent -
                      constraints.precedingScrollExtent -
                      AppScreen.endSpace,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppLogo(size: 96),
                  const SizedBox(height: 18),
                  Semantics(
                    header: true,
                    child: Text(
                      l.welcomeTitle,
                      style: appText(36, 52, FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l.welcomeBody,
                    style: appText(17, 29, FontWeight.w400, ink2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l.languageGroup,
            child: Row(
              spacing: 10,
              children: [
                language('ar', l.languageArabic),
                language('en', l.languageEnglish),
              ],
            ),
          ),
          AppButton(
            l.welcomeStart,
            () => context.push<void>('/welcome/currency'),
          ),
          Text(
            l.welcomePrivacy,
            textAlign: TextAlign.center,
            style: appText(14, 22, FontWeight.w400, ink2),
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton(
    this.name, {
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(20);
    return Pressable(
      onTap: onTap,
      selected: selected,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          color: tokens.s1,
          borderRadius: radius,
          border: Border.all(
            color: selected ? tokens.accent : Colors.transparent,
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Center(
            heightFactor: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 8,
                children: [
                  if (selected)
                    AppIcon(
                      'check',
                      size: 20,
                      color: tokens.accent,
                      strokeWidth: 2.4,
                    ),
                  Text(
                    name,
                    style: appText(17, 26, FontWeight.w600, tokens.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
