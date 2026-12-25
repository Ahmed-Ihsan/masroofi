import 'package:material_ui/material_ui.dart';

/// CSS `radial-gradient(<radiusX> <radiusY> at <center>, start, end)`: an
/// ellipse with radii given as fractions of the width and height of the box.
RadialGradient ellipseGradient({
  required Color start,
  required Color end,
  required Alignment center,
  required double radiusX,
  required double radiusY,
}) => RadialGradient(
  colors: [start, end],
  center: center,
  radius: 1,
  transform: _Stretch(center, radiusX, radiusY),
);

/// Turns the circle that Flutter draws, as wide as the shortest side of the
/// box, into the ellipse.
@immutable
class _Stretch extends GradientTransform {
  const _Stretch(this.center, this.radiusX, this.radiusY);

  final Alignment center;
  final double radiusX;
  final double radiusY;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final origin = center.withinRect(bounds);
    final radius = bounds.shortestSide;
    return Matrix4.translationValues(origin.dx, origin.dy, 0)
      ..scaleByDouble(
        bounds.width * radiusX / radius,
        bounds.height * radiusY / radius,
        1,
        1,
      )
      ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  }

  @override
  bool operator ==(Object other) =>
      other is _Stretch &&
      other.center == center &&
      other.radiusX == radiusX &&
      other.radiusY == radiusY;

  @override
  int get hashCode => Object.hash(center, radiusX, radiusY);
}
