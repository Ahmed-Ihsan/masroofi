import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';

/// Says that there is nothing to list. The last sliver of an `AppScreen`, in
/// the middle of the space that is left.
class EmptySliver extends StatelessWidget {
  const EmptySliver(this.title, {super.key, this.body, this.icon, this.action});

  final String title;
  final String? body;
  final String? icon;

  /// A button under the text.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ink2 = context.tokens.ink2;
    final endSpace = 24 + MediaQuery.paddingOf(context).bottom;
    return SliverLayoutBuilder(
      builder: (_, constraints) => SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: max(
              0,
              constraints.viewportMainAxisExtent -
                  constraints.precedingScrollExtent -
                  endSpace,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: icon == null ? 4 : 8,
            children: [
              if (icon case final icon?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: AppIcon(icon, size: 40, color: ink2, strokeWidth: 1.6),
                ),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: appText(20, 32, FontWeight.w600),
                ),
              ),
              if (body case final body?)
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: appText(15, 26, FontWeight.w400, ink2),
                ),
              if (action case final action?)
                Padding(padding: const EdgeInsets.only(top: 8), child: action),
            ],
          ),
        ),
      ),
    );
  }
}
