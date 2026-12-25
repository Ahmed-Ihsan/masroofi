import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../domain/models.dart';
import 'app_icon.dart';

/// The icon of a category on its colour.
class CategoryDisk extends StatelessWidget {
  const CategoryDisk({
    super.key,
    required this.icon,
    required this.color,
    this.size = 42,
  });

  final String icon;
  final CategoryColor color;
  final double size;

  @override
  Widget build(BuildContext context) => IconDisk(
    icon: icon,
    color: context.tokens.diskInk,
    background: context.tokens.category(color),
    size: size,
  );
}

/// An icon on a rounded square.
class IconDisk extends StatelessWidget {
  const IconDisk({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    this.size = 42,
  });

  final String icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular((size * 0.36).roundToDouble()),
    ),
    child: AppIcon(
      icon,
      size: (size * 0.5).roundToDouble(),
      color: color,
      strokeWidth: 2,
    ),
  );
}
