import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/ellipse_gradient.dart';
import 'keep_focus_visible.dart';

/// The frame of every page: the background with its glow, and content that is
/// centred on wide screens.
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    this.header,
    required this.slivers,
    this.bottom,
    this.gap = 20,
    this.topSpace = 32,
    this.bottomSpace = 24,
    this.avoidKeyboard = true,
  });

  static const double _maxWidth = 560;
  static const double _glowHeight = 260;

  /// Below the last sliver, when there is a [bottom].
  static const double endSpace = 8;

  /// Scrolls away with the content.
  final Widget? header;
  final List<Widget> slivers;

  /// Stays at the bottom, above the keyboard.
  final Widget? bottom;

  /// The space between the header and the slivers, and between these.
  final double gap;

  /// From the edges of the screen to the header, and to [bottom].
  final double topSpace;
  final double bottomSpace;

  /// Whether the page shrinks to stay above the keyboard.
  final bool avoidKeyboard;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final safe = MediaQuery.paddingOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sections = [
      if (header case final header?) SliverToBoxAdapter(child: header),
      ...slivers,
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          ),
      child: Scaffold(
        backgroundColor: tokens.bg,
        resizeToAvoidBottomInset: avoidKeyboard,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final side = max(20.0, (constraints.maxWidth - _maxWidth) / 2);
            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: _glowHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: ellipseGradient(
                        start: tokens.glow,
                        end: tokens.bg,
                        // 60 pixels above the top edge.
                        center: const Alignment(0, -1 - 120 / _glowHeight),
                        radiusX: 1.3,
                        radiusY: 1,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: safe.top),
                  child: Column(
                    children: [
                      Expanded(
                        child: KeepFocusVisible(
                          // By the bar with the tabs, or that of the phone.
                          covered: bottom == null ? safe.bottom : 0,
                          child: CustomScrollView(
                            slivers: [
                              for (final (index, sliver) in sections.indexed)
                                SliverPadding(
                                  padding: EdgeInsets.fromLTRB(
                                    side,
                                    index == 0
                                        ? max(8, topSpace - safe.top)
                                        : gap,
                                    side,
                                    0,
                                  ),
                                  sliver: sliver,
                                ),
                              SliverPadding(
                                padding: EdgeInsets.only(
                                  bottom: bottom == null
                                      ? 24 + safe.bottom
                                      : endSpace,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (bottom case final bottom?)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            side,
                            12,
                            side,
                            max(bottomSpace, safe.bottom + 8),
                          ),
                          child: bottom,
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
