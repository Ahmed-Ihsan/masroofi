import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/app/today.dart';
import 'package:msrofy/core/local_date.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.instance;

  ProviderContainer containerAt(DateTime Function() now) =>
      ProviderContainer(overrides: [nowProvider.overrideWithValue(now)]);

  test('the day changes at each midnight while the app stays open', () {
    fakeAsync((async) {
      final start = DateTime(2026, 12, 25, 23, 59, 30);
      final container = containerAt(() => start.add(async.elapsed));
      final days = <LocalDate>[];
      container.listen(
        todayProvider,
        (_, day) => days.add(day),
        fireImmediately: true,
      );
      expect(days, [LocalDate(2026, 12, 25)]);

      async.elapse(const Duration(minutes: 1));
      expect(days.last, LocalDate(2026, 12, 26));

      async.elapse(const Duration(days: 1));
      expect(days, [
        LocalDate(2026, 12, 25),
        LocalDate(2026, 12, 26),
        LocalDate(2026, 12, 27),
      ]);

      container.dispose();
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('the day is read again when the app is resumed', () {
    var now = DateTime(2026, 12, 25, 12);
    final container = containerAt(() => now);
    addTearDown(container.dispose);
    container.listen(todayProvider, (_, _) {});
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }

    now = DateTime(2026, 12, 26, 9);
    expect(container.read(todayProvider), LocalDate(2026, 12, 25));
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }

    expect(container.read(todayProvider), LocalDate(2026, 12, 26));
  });

  test('midnight is rescheduled after the clock moves in the background', () {
    fakeAsync((async) {
      var offset = Duration.zero;
      final start = DateTime(2026, 12, 25, 12);
      final container = containerAt(() => start.add(async.elapsed).add(offset));
      container.listen(todayProvider, (_, _) {});
      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive);

      // 23:00 on the same day: the old timer would fire 11 hours late.
      offset = const Duration(hours: 11);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      async.elapse(const Duration(hours: 1));

      expect(container.read(todayProvider), LocalDate(2026, 12, 26));
      container.dispose();
    });
  });
}
