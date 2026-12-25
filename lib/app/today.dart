import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/local_date.dart';

/// The clock of the app, replaced in tests.
final nowProvider = Provider<DateTime Function()>((_) => DateTime.now);

final todayProvider = NotifierProvider<TodayNotifier, LocalDate>(
  TodayNotifier.new,
);

/// The current day. It changes at midnight, and when the app is resumed after
/// the day, the clock or the time zone has changed.
class TodayNotifier extends Notifier<LocalDate> {
  Timer? _midnight;

  @override
  LocalDate build() {
    final now = ref.watch(nowProvider)();
    final lifecycle = AppLifecycleListener(onResume: _refresh);
    ref.onDispose(() {
      lifecycle.dispose();
      _midnight?.cancel();
    });
    _scheduleMidnight(now);
    return LocalDate.fromDateTime(now);
  }

  void _refresh() {
    final now = ref.read(nowProvider)();
    _scheduleMidnight(now);
    state = LocalDate.fromDateTime(now);
  }

  void _scheduleMidnight(DateTime now) {
    _midnight?.cancel();
    // Not "in 24 hours": a day is shorter or longer when the clocks change.
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(next.difference(now), _refresh);
  }
}

/// This month up to today. A later day, possible after the phone's clock was
/// moved back, does not count until it comes.
final monthToDateProvider = Provider<DateRange>((ref) {
  final today = ref.watch(todayProvider);
  return DateRange(today.firstOfMonth, today);
});
