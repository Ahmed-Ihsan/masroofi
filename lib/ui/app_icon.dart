import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

Map<String, String> _paths = const {};

/// Reads the icons once, so that [AppIcon] never waits for them.
Future<void> loadAppIcons() async {
  final json = await rootBundle.loadString('assets/icons.json');
  _paths = (jsonDecode(json) as Map<String, dynamic>).cast<String, String>();
}

/// A line icon from `assets/icons.json`. Not read by screen readers: whatever
/// holds it has the label.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.name, {
    super.key,
    this.size = 22,
    this.color,
    this.strokeWidth = 1.9,
  });

  /// Arrows are drawn for right-to-left pages.
  static const _directional = {'back', 'fwd'};

  final String name;
  final double size;

  /// The colour of the surrounding text when null.
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final paths = _paths[name];
    if (paths == null) throw ArgumentError.value(name, 'name', 'No such icon');

    final icon = SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
      'fill="none" stroke="#000" stroke-width="$strokeWidth" '
      'stroke-linecap="round" stroke-linejoin="round">$paths</svg>',
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(
        color ??
            DefaultTextStyle.of(context).style.color ??
            Theme.of(context).colorScheme.onSurface,
        BlendMode.srcIn,
      ),
    );
    return Transform.flip(
      flipX:
          _directional.contains(name) &&
          Directionality.of(context) == TextDirection.ltr,
      child: icon,
    );
  }
}
