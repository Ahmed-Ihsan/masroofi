import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/local_date.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../domain/daily_allowance.dart';

/// The spending of each day of the month: a bar for a past day, a pill that
/// fills up for today, and a dot for a day to come.
class MonthStripView extends StatelessWidget {
  const MonthStripView(
    this.bars,
    this.colors, {
    super.key,
    required DateRange this.days,
  }) : _isEmpty = false;

  /// Only a line of dots, silent for screen readers.
  const MonthStripView.empty(this.bars, this.colors, {super.key})
    : _isEmpty = true,
      days = null;

  final List<DayBar> bars;
  final HeroColors colors;

  /// The days of [bars], for the labels under them.
  final DateRange? days;
  final bool _isEmpty;

  /// The day alone in a calendar month, where the month is in the header.
  (String, String) _edges(DateRange days, String lang) {
    final DateRange(:start, :end) = days;
    final isMonth = start == start.firstOfMonth && end == start.lastOfMonth;
    return isMonth
        ? ('${start.day}', '${end.day}')
        : (plainDayLabel(start, lang), plainDayLabel(end, lang));
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final days = this.days;
    if (_isEmpty || days == null) {
      return ExcludeSemantics(
        child: CustomPaint(
          size: const Size(double.infinity, 12),
          painter: _StripPainter(
            bars: bars,
            colors: colors,
            direction: direction,
            barsHeight: 12,
          ),
        ),
      );
    }

    final scaler = MediaQuery.textScalerOf(context);
    final (first, last) = _edges(days, context.l10n.localeName);
    final style = DefaultTextStyle.of(context).style.merge(appText(12, 18));
    return Semantics(
      label: context.l10n.dailySpending,
      child: CustomPaint(
        size: Size(
          double.infinity,
          _StripPainter.fullHeight + _StripPainter.axisGap + scaler.scale(18),
        ),
        painter: _StripPainter(
          bars: bars,
          colors: colors,
          direction: direction,
          barsHeight: _StripPainter.fullHeight,
          axis: (
            first: first,
            today: context.l10n.today,
            last: last,
            style: style,
            scaler: scaler,
          ),
        ),
      ),
    );
  }
}

/// The labels under the bars.
typedef _Axis = ({
  String first,
  String today,
  String last,
  TextStyle style,
  TextScaler scaler,
});

class _StripPainter extends CustomPainter {
  _StripPainter({
    required this.bars,
    required this.colors,
    required this.direction,
    required this.barsHeight,
    this.axis,
  });

  static const double fullHeight = 60;
  static const double axisGap = 6;

  static const double _gap = 3;
  static const double _dotHeight = 5;
  static const double _emptyHeight = 3;
  static const double _radius = 3;
  static const double _todayWidth = 16;
  static const double _todayHeight = 36;
  static const double _labelGap = 6;

  final List<DayBar> bars;
  final HeroColors colors;
  final TextDirection direction;
  final double barsHeight;
  final _Axis? axis;

  @override
  void paint(Canvas canvas, Size size) {
    final todayIndex = bars.indexWhere((bar) => bar.kind == DayBarKind.today);
    final hasToday = todayIndex >= 0;
    final narrow = bars.length - (hasToday ? 1 : 0);
    final free = size.width - _gap * (bars.length - 1);
    final barWidth = max(0.0, (free - (hasToday ? _todayWidth : 0)) / narrow);

    var start = 0.0;
    var todayCenter = 0.0;
    for (final bar in bars) {
      final isToday = bar.kind == DayBarKind.today;
      final width = isToday ? _todayWidth : barWidth;
      final left = switch (direction) {
        TextDirection.ltr => start,
        TextDirection.rtl => size.width - start - width,
      };
      if (isToday) todayCenter = left + width / 2;
      _paintBar(canvas, bar, left, width);
      start += width + _gap;
    }
    if (axis case final axis? when hasToday) {
      _paintAxis(canvas, size, axis, todayCenter);
    }
  }

  void _paintBar(Canvas canvas, DayBar bar, double left, double width) {
    void rect(double top, double height, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, width, height),
        const Radius.circular(_radius),
      ),
      Paint()..color = color,
    );
    void standing(double height, Color color) =>
        rect(barsHeight - height, height, color);

    switch (bar.kind) {
      case DayBarKind.inactive:
        standing(_dotHeight, colors.dot.withValues(alpha: 0.45));
      case DayBarKind.future:
        standing(_dotHeight, colors.dot);
      case DayBarKind.past when bar.clipped:
        // Cut near its top, as it goes on beyond the strip.
        rect(0, _dotHeight, colors.bar);
        standing(barsHeight - _dotHeight - _gap, colors.bar);
      case DayBarKind.past when bar.fraction == 0:
        standing(_emptyHeight, colors.bar);
      case DayBarKind.past:
        standing(max(_dotHeight, bar.fraction * barsHeight), colors.bar);
      case DayBarKind.today:
        _paintToday(canvas, bar, left, width);
    }
  }

  void _paintToday(Canvas canvas, DayBar bar, double left, double width) {
    final pill = Rect.fromLTWH(
      left,
      barsHeight - _todayHeight,
      width,
      _todayHeight,
    );
    final shape = RRect.fromRectAndRadius(pill, Radius.circular(width / 2));
    canvas.drawRRect(shape, Paint()..color = colors.track);
    if (bar.fraction == 0) return;
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        Rect.fromLTRB(
          pill.left,
          pill.bottom - bar.fraction * _todayHeight,
          pill.right,
          pill.bottom,
        ),
        Paint()..color = colors.fill,
      )
      ..restore();
  }

  /// The first and last day at the edges, and today under its bar. An edge
  /// that is too close to today has no label.
  void _paintAxis(Canvas canvas, Size size, _Axis axis, double todayCenter) {
    TextPainter label(String text, FontWeight weight, Color color) =>
        TextPainter(
          text: TextSpan(
            text: text,
            style: axis.style.copyWith(fontWeight: weight, color: color),
          ),
          textDirection: direction,
          textScaler: axis.scaler,
          maxLines: 1,
        )..layout();

    final top = barsHeight + axisGap;
    final today = label(axis.today, FontWeight.w600, colors.ink);
    final todayLeft = (todayCenter - today.width / 2)
        .clamp(0.0, max(0.0, size.width - today.width))
        .toDouble();
    today.paint(canvas, Offset(todayLeft, top));

    final first = label(axis.first, FontWeight.w400, colors.ink2);
    final last = label(axis.last, FontWeight.w400, colors.ink2);
    final (left, right) = switch (direction) {
      TextDirection.ltr => (first, last),
      TextDirection.rtl => (last, first),
    };
    if (left.width + _labelGap <= todayLeft) {
      left.paint(canvas, Offset(0, top));
    }
    final rightStart = size.width - right.width;
    if (todayLeft + today.width + _labelGap <= rightStart) {
      right.paint(canvas, Offset(rightStart, top));
    }
    for (final painter in [today, first, last]) {
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      !listEquals(old.bars, bars) ||
      old.colors != colors ||
      old.direction != direction ||
      old.barsHeight != barsHeight ||
      old.axis != axis;
}
