import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';

const double _radius = 98;
const double _thickness = 24;

/// The empty angle between two parts: 5 pixels along the ring.
const double donutGap = 5 / _radius;

/// The smallest part is still wide enough to be seen.
const double _minSweep = 4 * pi / 180;

/// The share of the ring that one part has, with half a gap on each side. In
/// radians, clockwise from the top.
typedef DonutSlot = ({double start, double sweep});

/// Divides the ring between [amounts], which are positive. What the small
/// parts need to be seen is taken from the others by their size.
List<DonutSlot> donutSlots(List<int> amounts) {
  const least = _minSweep + donutGap;
  final small = <int>{};
  late double anglePerUnit;
  bool isTooSmall(int i) =>
      !small.contains(i) && amounts[i] * anglePerUnit < least;

  // Each time some are enlarged, less is left for the others.
  while (true) {
    var rest = 0;
    for (final (i, amount) in amounts.indexed) {
      if (!small.contains(i)) rest += amount;
    }
    anglePerUnit = rest == 0 ? 0 : (2 * pi - small.length * least) / rest;
    final found = [
      for (var i = 0; i < amounts.length; i++)
        if (isTooSmall(i)) i,
    ];
    if (found.isEmpty) break;
    small.addAll(found);
  }

  final slots = <DonutSlot>[];
  var start = 0.0;
  for (final (i, amount) in amounts.indexed) {
    final sweep = small.contains(i) ? least : amount * anglePerUnit;
    slots.add((start: start, sweep: sweep));
    start += sweep;
  }
  return slots;
}

/// A ring with a part for each of [amounts], around [child]. Without amounts,
/// it is an empty track.
///
/// Read by screen readers as an image called [label]: the page lists the same
/// figures as text.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.amounts,
    required this.colors,
    required this.child,
    this.label,
    this.selected,
    this.onTap,
  });

  static const double _size = 248;

  /// Around the middle of the ring, which is thinner than a finger.
  static const double _touchThickness = 48;

  /// As wide and high as fits in the hole.
  static const _childSize = Size(136, 100);

  final List<int> amounts;

  /// One for each of [amounts].
  final List<Color> colors;
  final Widget child;
  final String? label;

  /// The part that stands out from the others.
  final int? selected;

  /// Called with the part under the finger, and not for taps off the ring.
  final ValueChanged<int>? onTap;

  void _handleTap(Offset position) {
    final offset = position - const Offset(_size / 2, _size / 2);
    if ((offset.distance - _radius).abs() > _touchThickness / 2) return;
    // Clockwise from the top; Dart's % is never negative.
    final angle = atan2(offset.dx, -offset.dy) % (2 * pi);
    final index = donutSlots(amounts)
        .lastIndexWhere((slot) => slot.start <= angle);
    if (index >= 0) onTap?.call(index);
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Semantics(
          image: label != null,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (details) => _handleTap(details.localPosition),
            child: CustomPaint(
              size: const Size.square(_size),
              painter: _DonutPainter(
                amounts: amounts,
                colors: colors,
                track: context.tokens.s2,
                selected: selected,
              ),
            ),
          ),
        ),
        // Large text shrinks to stay inside the ring.
        IgnorePointer(
          child: SizedBox.fromSize(
            size: _childSize,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(width: _childSize.width, child: child),
            ),
          ),
        ),
      ],
    ),
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.amounts,
    required this.colors,
    required this.track,
    required this.selected,
  });

  static const double _fadedOpacity = 0.3;

  final List<int> amounts;
  final List<Color> colors;
  final Color track;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    if (amounts.length < 2) {
      canvas.drawCircle(center, _radius, _stroke(colors.firstOrNull ?? track));
      return;
    }
    canvas
      ..save()
      ..translate(center.dx, center.dy);
    for (final (i, slot) in donutSlots(amounts).indexed) {
      final isFaded = selected != null && selected != i;
      _paintPart(
        canvas,
        slot,
        isFaded ? colors[i].withValues(alpha: _fadedOpacity) : colors[i],
      );
    }
    canvas.restore();
  }

  void _paintPart(Canvas canvas, DonutSlot slot, Color color) {
    final sweep = slot.sweep - donutGap;
    final length = sweep * _radius;
    if (length > _thickness) {
      // The round ends are drawn outside the arc.
      const end = _thickness / 2 / _radius;
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: _radius),
        slot.start + donutGap / 2 + end - pi / 2,
        sweep - 2 * end,
        false,
        _stroke(color)..strokeCap = StrokeCap.round,
      );
      return;
    }
    // Too short for two round ends: a pill across the ring.
    canvas
      ..save()
      ..rotate(slot.start + slot.sweep / 2)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: const Offset(0, -_radius),
            width: length,
            height: _thickness,
          ),
          Radius.circular(length / 2),
        ),
        Paint()..color = color,
      )
      ..restore();
  }

  Paint _stroke(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = _thickness
    ..color = color;

  /// Cheap to paint, and only rebuilt when something changed.
  @override
  bool shouldRepaint(_DonutPainter oldDelegate) => true;
}
