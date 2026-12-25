import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// The floating bar under the four tabs, with the button that adds a
/// transaction. Use it with [Scaffold.extendBody].
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.current,
    required this.onTab,
    required this.onAdd,
  });

  static const double _maxWidth = 560;

  /// Below this width, the name of the open tab needs the space around it.
  static const double _compactWidth = 380;

  /// The index of the open tab.
  final int current;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < _compactWidth;
    final side = max(isCompact ? 12.0 : 16.0, (width - _maxWidth) / 2);

    return Stack(
      children: [
        // Page content fades out behind the bar, but can still be tapped.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [tokens.bg, tokens.bg.withValues(alpha: 0)],
                  stops: const [0.55, 1],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            side,
            36,
            side,
            max(20, MediaQuery.paddingOf(context).bottom + 8),
          ),
          child: Row(
            spacing: isCompact ? 8 : 10,
            children: [
              Expanded(child: _tabs(context, isCompact)),
              _addButton(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tabs(BuildContext context, bool isCompact) {
    final tokens = context.tokens;
    final l = context.l10n;
    final tabs = [
      ('home', l.tabHome),
      ('list', l.tabActivity),
      ('pie', l.tabStats),
      ('wallet', l.tabWallets),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l.navigation,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: tokens.nav,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [tokens.shadow],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (index, (icon, name)) in tabs.indexed)
              if (index == current)
                Flexible(
                  child: _Tab(
                    icon: icon,
                    name: name,
                    isOpen: true,
                    isCompact: isCompact,
                    onTap: () => onTab(index),
                  ),
                )
              else
                _Tab(
                  icon: icon,
                  name: name,
                  isOpen: false,
                  isCompact: isCompact,
                  onTap: () => onTab(index),
                ),
          ],
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [tokens.shadow],
      ),
      child: Pressable(
        onTap: onAdd,
        label: context.l10n.addTxn,
        borderRadius: BorderRadius.circular(32),
        child: Ink(
          width: 64,
          height: 64,
          decoration: BoxDecoration(color: tokens.lime, shape: BoxShape.circle),
          child: Center(
            child: AppIcon(
              'plus',
              size: 28,
              color: tokens.onLime,
              strokeWidth: 2.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.name,
    required this.isOpen,
    required this.isCompact,
    required this.onTap,
  });

  static const double _height = 52;

  final String icon;
  final String name;
  final bool isOpen;
  final bool isCompact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: name,
    selected: isOpen,
    borderRadius: BorderRadius.circular(_height / 2),
    child: isOpen ? _open(context) : _closed(context),
  );

  Widget _closed(BuildContext context) => SizedBox(
    width: isCompact ? 48 : 50,
    height: _height,
    child: Center(child: AppIcon(icon, color: context.tokens.ink2)),
  );

  Widget _open(BuildContext context) {
    final tokens = context.tokens;
    return Ink(
      height: _height,
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 10 : 18),
      decoration: BoxDecoration(
        color: tokens.pill,
        borderRadius: BorderRadius.circular(_height / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: isCompact ? 6 : 8,
        children: [
          AppIcon(icon, size: 21, color: tokens.onPill, strokeWidth: 2.1),
          // The bar cannot grow with the text, so a long name shrinks to fit.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                maxLines: 1,
                style: appText(14, 22, FontWeight.w600, tokens.onPill),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
