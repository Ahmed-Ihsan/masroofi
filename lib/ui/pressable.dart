import 'package:material_ui/material_ui.dart';

/// Something that can be tapped, read as a single button.
///
/// Give [child] its background with an [Ink], or the ripple is hidden by it.
class Pressable extends StatelessWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.label,
    this.selected,
    this.exclusive = true,
  });

  /// Disabled when null.
  final VoidCallback? onTap;
  final Widget child;
  final BorderRadius borderRadius;

  /// Read instead of the texts of [child].
  final String? label;

  /// Null when this is not one of several options.
  final bool? selected;

  /// Whether selecting this one takes the place of another.
  final bool exclusive;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      inMutuallyExclusiveGroup: selected != null && exclusive ? true : null,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          splashFactory: MediaQuery.disableAnimationsOf(context)
              ? NoSplash.splashFactory
              : null,
          child: label == null ? child : ExcludeSemantics(child: child),
        ),
      ),
    ),
  );
}
