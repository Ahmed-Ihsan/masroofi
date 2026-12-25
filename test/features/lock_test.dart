import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/app.dart';
import 'package:msrofy/app/app_root.dart';
import 'package:msrofy/core/l10n/app_localizations.dart';
import 'package:msrofy/core/l10n/app_localizations_ar.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/app_data_repository.dart';
import 'package:msrofy/data/db/database.dart' hide SettingsRow;
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/features/lock/device_auth.dart';
import 'package:msrofy/features/lock/secure_window.dart';
import 'package:msrofy/ui/money_text.dart';
import 'package:msrofy/ui/number_pad.dart';
import 'package:msrofy/ui/settings_row.dart';

import '../support/demo_data.dart';
import '../support/lock_fakes.dart';
import '../support/pump_app.dart';
import '../support/test_db.dart';

const _title = 'مصروفي مقفل';
const _open = 'فتح';
const _stopped = 'أُوقف قفل التطبيق لأن الهاتف بلا قفل شاشة';
const _needsScreenLock = 'فعّل قفل شاشة الهاتف أولًا';
const _toggle = 'قفل التطبيق';

Future<void> _seedLocked(AppDatabase db) async {
  await seedDemo(db);
  await SettingsRepository(db).update((s) => s.copyWith(lockEnabled: true));
}

/// A clock that only moves when told to.
class _Clock {
  DateTime now = DateTime(2026, 12, 25, 12);

  void pass(Duration time) => now = now.add(time);
}

void _setLifecycle(WidgetTester t, List<AppLifecycleState> states) =>
    states.forEach(t.binding.handleAppLifecycleStateChanged);

/// Another app or the home screen is in front.
void _leave(WidgetTester t) => _setLifecycle(t, const [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
]);

void _comeBack(WidgetTester t) => _setLifecycle(t, const [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
]);

Future<void> _beAwayFor(WidgetTester t, _Clock clock, Duration time) async {
  _leave(t);
  clock.pass(time);
  _comeBack(t);
  await t.pumpAndSettle();
}

Future<void> _tapText(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text));
  await t.pumpAndSettle();
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

Future<bool> _isLockSaved(WidgetTester t, AppDatabase db) async {
  late AppSettings settings;
  await pumpWork(
    t,
    SettingsRepository(db).load().then((saved) => settings = saved),
  );
  return settings.lockEnabled;
}

/// What a screen reader can reach.
List<String> _spoken(WidgetTester t) => [
  for (final node in t.semantics.simulatedAccessibilityTraversal()) node.label,
];

/// The system's back button.
Future<void> _pressBack(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}

/// The back gesture of Android 14 and later, which does not go through
/// [_pressBack] when the page moves with the finger.
Future<void> _swipeBack(WidgetTester t) async {
  Future<void> send(String method, [Map<String, Object?>? event]) async {
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/backgesture',
      const StandardMethodCodec().encodeMethodCall(MethodCall(method, event)),
      (_) {},
    );
    await t.pump();
  }

  Map<String, Object?> at(double progress) => {
    'touchOffset': [5.0, 300.0],
    'progress': progress,
    'swipeEdge': 0,
  };
  await send('startBackGesture', at(0));
  await send('updateBackGestureProgress', at(0.8));
  await send('commitBackGesture');
  await t.pumpAndSettle();
}

void main() {
  // A test may stop while the app is in the background.
  setUp(() {
    final binding = TestWidgetsFlutterBinding.instance;
    if (binding.lifecycleState != AppLifecycleState.resumed) {
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }
  });

  group('at the start', () {
    testWidgets('nothing of the user is shown, from the first frame', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await pumpApp(
        t,
        seed: _seedLocked,
        auth: FakeDeviceAuth(answer: null),
        settle: false,
      );
      expect(find.text(_title), findsOneWidget);
      expect(find.byType(MoneyText), findsNothing);

      await t.pumpAndSettle();
      expect(find.byType(MoneyText), findsNothing);
      expect(_spoken(t), [
        'شعار مصروفي',
        _title,
        'استخدم بصمتك أو رمز الجهاز',
        _open,
      ]);
      semantics.dispose();
    });

    testWidgets('the prompt comes by itself, and opens the app', (t) async {
      final auth = FakeDeviceAuth(answer: null);
      await pumpApp(t, seed: _seedLocked, auth: auth);
      expect(auth.prompts, 1);

      auth.finish(AuthResult.success);
      await t.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.byType(MoneyText), findsWidgets);
    });

    testWidgets('the prompt waits until the app is in front', (t) async {
      final auth = FakeDeviceAuth(answer: null);
      _setLifecycle(t, [AppLifecycleState.inactive]);
      await pumpApp(t, seed: _seedLocked, auth: auth);
      expect(auth.prompts, 0);

      _setLifecycle(t, [AppLifecycleState.resumed]);
      await t.pumpAndSettle();
      expect(auth.prompts, 1);
    });

    testWidgets('there is no lock when it is off', (t) async {
      final auth = FakeDeviceAuth();
      await pumpApp(t, seed: seedDemo, auth: auth);
      expect(find.text(_title), findsNothing);
      expect(auth.prompts, 0);
    });
  });

  group('coming back', () {
    for (final (name, away, locks) in [
      ('after 59 seconds does not lock', const Duration(seconds: 59), false),
      ('after 60 seconds locks', const Duration(seconds: 60), true),
      ('with the clock moved back locks', const Duration(hours: -1), true),
    ]) {
      testWidgets(name, (t) async {
        final clock = _Clock();
        final auth = FakeDeviceAuth();
        await pumpApp(t, seed: _seedLocked, auth: auth, clock: () => clock.now);
        expect(auth.prompts, 1);

        auth.answer = null;
        await _beAwayFor(t, clock, away);
        expect(find.text(_title), locks ? findsOneWidget : findsNothing);
        expect(auth.prompts, locks ? 2 : 1);
      });
    }

    testWidgets('locks before the first frame', (t) async {
      final clock = _Clock();
      final auth = FakeDeviceAuth();
      await pumpApp(t, seed: _seedLocked, auth: auth, clock: () => clock.now);
      auth.answer = null;
      _leave(t);
      clock.pass(const Duration(minutes: 5));
      _setLifecycle(t, const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
      ]);
      await t.pump();
      expect(find.text(_title), findsOneWidget);
      expect(find.byType(MoneyText), findsNothing);
    });

    testWidgets('does not lock when the lock is off', (t) async {
      final clock = _Clock();
      await pumpApp(t, seed: seedDemo, clock: () => clock.now);
      await _beAwayFor(t, clock, const Duration(hours: 5));
      expect(find.text(_title), findsNothing);
    });

    testWidgets('time spent behind a dialog of the phone does not count', (
      t,
    ) async {
      final clock = _Clock();
      await pumpApp(t, seed: _seedLocked, clock: () => clock.now);
      _setLifecycle(t, [AppLifecycleState.inactive]);
      clock.pass(const Duration(hours: 1));
      _setLifecycle(t, [AppLifecycleState.resumed]);
      await t.pumpAndSettle();
      expect(find.text(_title), findsNothing);
    });

    testWidgets('to an app that stayed locked asks again after a minute', (
      t,
    ) async {
      final clock = _Clock();
      final auth = FakeDeviceAuth(answer: AuthResult.failed);
      await pumpApp(t, seed: _seedLocked, auth: auth, clock: () => clock.now);
      expect(auth.prompts, 1);

      await _beAwayFor(t, clock, const Duration(seconds: 30));
      expect(auth.prompts, 1);
      await _beAwayFor(t, clock, const Duration(minutes: 2));
      expect(auth.prompts, 2);
    });
  });

  testWidgets('an unsaved amount is still there after the lock', (t) async {
    final amount = find.text(
      '${ltrIsolate('4,500')}\u00A0د.ع',
      findRichText: true,
    );
    final clock = _Clock();
    final auth = FakeDeviceAuth();
    await pumpApp(t, seed: _seedLocked, auth: auth, clock: () => clock.now);
    appRouter(t).push('/txn/new').ignore();
    await t.pumpAndSettle();
    for (final key in ['4', '5', '0', '0']) {
      await t.tap(
        find.descendant(of: find.byType(NumberPad), matching: find.text(key)),
      );
    }
    await t.pumpAndSettle();
    expect(amount, findsOneWidget);

    auth.answer = null;
    await _beAwayFor(t, clock, const Duration(minutes: 5));
    expect(amount, findsNothing);

    auth.finish(AuthResult.success);
    await t.pumpAndSettle();
    expect(amount, findsOneWidget);
  });

  group('back', () {
    for (final (name, goBack) in [
      ('the button', _pressBack),
      ('the gesture', _swipeBack),
    ]) {
      testWidgets('$name does not get past the lock', (t) async {
        final clock = _Clock();
        final auth = FakeDeviceAuth();
        await pumpApp(t, seed: _seedLocked, auth: auth, clock: () => clock.now);
        for (final page in ['/settings', '/privacy']) {
          appRouter(t).push(page).ignore();
          await t.pumpAndSettle();
        }

        auth.answer = null;
        await _beAwayFor(t, clock, const Duration(minutes: 5));
        await goBack(t);
        expect(find.text(_title), findsOneWidget);
        expect(appLocation(t), '/privacy');

        auth.finish(AuthResult.success);
        await t.pumpAndSettle();
        await goBack(t);
        expect(appLocation(t), '/settings');
      });
    }
  });

  testWidgets('a failure leaves it locked, with a button to try again', (
    t,
  ) async {
    final auth = FakeDeviceAuth(answer: AuthResult.failed);
    await pumpApp(t, seed: _seedLocked, auth: auth);
    expect(find.text(_title), findsOneWidget);
    // The app is in front again once the prompt has closed.
    _setLifecycle(t, const [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await t.pumpAndSettle();
    expect(auth.prompts, 1);

    auth.answer = AuthResult.success;
    await _tapText(t, _open);
    expect(auth.prompts, 2);
    expect(find.text(_title), findsNothing);
  });

  group('a prompt that puts the app in the background', () {
    // The page for the phone's PIN covers the app on older phones.
    for (final (name, resultFirst) in [
      ('and answers before it is back', true),
      ('and answers after it is back', false),
    ]) {
      testWidgets('$name shows no second one, and does not lock', (t) async {
        final clock = _Clock();
        final auth = FakeDeviceAuth(answer: null);
        await pumpApp(t, seed: _seedLocked, auth: auth, clock: () => clock.now);

        _leave(t);
        clock.pass(const Duration(minutes: 3));
        if (resultFirst) {
          auth.finish(AuthResult.success);
          await t.idle();
          _comeBack(t);
        } else {
          _comeBack(t);
          await t.pumpAndSettle();
          expect(auth.prompts, 1);
          auth.finish(AuthResult.success);
        }
        await t.pumpAndSettle();
        expect(auth.prompts, 1);
        expect(find.text(_title), findsNothing);

        // The time in the prompt is not counted later either.
        await _beAwayFor(t, clock, const Duration(seconds: 30));
        expect(find.text(_title), findsNothing);
      });
    }

    testWidgets('and is left there asks again after a minute', (t) async {
      final clock = _Clock();
      final auth = FakeDeviceAuth(answer: null);
      await pumpApp(t, seed: _seedLocked, auth: auth, clock: () => clock.now);
      _leave(t);
      auth.finish(AuthResult.failed);
      await t.idle();
      clock.pass(const Duration(minutes: 10));
      _comeBack(t);
      await t.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
      expect(auth.prompts, 2);
    });
  });

  group('a phone whose screen lock was removed', () {
    testWidgets('opens the app, and turns its lock off', (t) async {
      final window = FakeSecureWindow();
      final db = await pumpApp(
        t,
        seed: _seedLocked,
        auth: FakeDeviceAuth(isSecure: false),
        window: window,
      );
      expect(find.text(_title), findsNothing);
      expect(find.text(_stopped), findsOneWidget);
      expect(window.calls, [false]);
      expect(await _isLockSaved(t, db), isFalse);
    });

    testWidgets('opens the app even when that cannot be saved', (t) async {
      await pumpApp(
        t,
        seed: (db) async {
          await _seedLocked(db);
          await db.customStatement(
            'CREATE TRIGGER full BEFORE UPDATE ON settings '
            "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
          );
        },
        auth: FakeDeviceAuth(isSecure: false),
      );
      expect(t.takeException(), isNotNull);
      expect(find.text(_title), findsNothing);
      expect(find.text(_stopped), findsNothing);
    });
  });

  group('the setting', () {
    Future<AppDatabase> pumpSettings(
      WidgetTester t, {
      required FakeDeviceAuth auth,
      FakeSecureWindow? window,
      Future<void> Function(AppDatabase) seed = seedDemo,
      DateTime Function()? clock,
    }) => pumpApp(
      t,
      location: '/settings',
      size: const Size(390, 1084),
      seed: seed,
      auth: auth,
      window: window,
      clock: clock,
    );

    ({bool isOn, bool isEnabled}) toggle(WidgetTester t) {
      final flags = t
          .getSemantics(find.text(_toggle))
          .getSemanticsData()
          .flagsCollection;
      return (
        isOn: flags.isToggled == Tristate.isTrue,
        isEnabled: flags.isEnabled == Tristate.isTrue,
      );
    }

    testWidgets('turns on after the user is recognised, without locking now', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final auth = FakeDeviceAuth(answer: null);
      final window = FakeSecureWindow();
      final db = await pumpSettings(t, auth: auth, window: window);
      expect(toggle(t), (isOn: false, isEnabled: true));

      await _tapText(t, _toggle);
      expect(auth.prompts, 1);
      expect(await _isLockSaved(t, db), isFalse);
      expect(window.calls, isEmpty);

      auth.finish(AuthResult.success);
      await t.pumpAndSettle();
      expect(toggle(t), (isOn: true, isEnabled: true));
      expect(await _isLockSaved(t, db), isTrue);
      expect(window.calls, [true]);
      expect(find.text(_title), findsNothing);
      semantics.dispose();
    });

    testWidgets('locks from then on', (t) async {
      final clock = _Clock();
      final auth = FakeDeviceAuth();
      await pumpSettings(t, auth: auth, clock: () => clock.now);
      await _tapText(t, _toggle);
      auth.answer = null;
      await _beAwayFor(t, clock, const Duration(minutes: 1));
      expect(find.text(_title), findsOneWidget);
    });

    testWidgets('a long prompt in the background does not lock', (t) async {
      final clock = _Clock();
      final auth = FakeDeviceAuth(answer: null);
      final db = await pumpSettings(t, auth: auth, clock: () => clock.now);
      await _tapText(t, _toggle);
      _leave(t);
      clock.pass(const Duration(minutes: 3));
      _comeBack(t);
      auth.finish(AuthResult.success);
      await t.pumpAndSettle();
      expect(await _isLockSaved(t, db), isTrue);
      expect(find.text(_title), findsNothing);
    });

    testWidgets('stays off when the user is not recognised', (t) async {
      final semantics = t.ensureSemantics();
      final db = await pumpSettings(
        t,
        auth: FakeDeviceAuth(answer: AuthResult.failed),
      );
      await _tapText(t, _toggle);
      expect(toggle(t), (isOn: false, isEnabled: true));
      expect(await _isLockSaved(t, db), isFalse);
      semantics.dispose();
    });

    testWidgets('turns off at once', (t) async {
      final semantics = t.ensureSemantics();
      final auth = FakeDeviceAuth();
      final window = FakeSecureWindow();
      final db = await pumpSettings(
        t,
        auth: auth,
        window: window,
        seed: _seedLocked,
      );
      await _tapText(t, _toggle);
      expect(toggle(t), (isOn: false, isEnabled: true));
      expect(await _isLockSaved(t, db), isFalse);
      expect(window.calls, [false]);
      expect(auth.prompts, 1, reason: 'Only the one at the start');
      semantics.dispose();
    });

    testWidgets('needs a screen lock, and notices when one is added', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final auth = FakeDeviceAuth(isSecure: false);
      await pumpSettings(t, auth: auth);
      expect(find.text(_needsScreenLock), findsOneWidget);
      expect(toggle(t), (isOn: false, isEnabled: false));
      expect(
        t.widget<SettingsRow>(find.widgetWithText(SettingsRow, _toggle)).onTap,
        isNull,
      );

      auth.isSecure = true;
      _leave(t);
      _comeBack(t);
      await t.pumpAndSettle();
      expect(find.text(_needsScreenLock), findsNothing);
      expect(toggle(t), (isOn: false, isEnabled: true));
      semantics.dispose();
    });

    testWidgets('can be turned off without a screen lock', (t) async {
      final semantics = t.ensureSemantics();
      final auth = FakeDeviceAuth();
      await pumpSettings(t, auth: auth, seed: _seedLocked);
      auth.isSecure = false;
      _leave(t);
      _comeBack(t);
      await t.pumpAndSettle();
      expect(toggle(t), (isOn: true, isEnabled: true));
      semantics.dispose();
    });

    testWidgets('deleting all data shows the window again', (t) async {
      final window = FakeSecureWindow();
      final db = await pumpApp(t, seed: _seedLocked, window: window);
      await pumpWork(t, AppDataRepository(db).deleteAll());
      expect(window.calls, [false]);
    });
  });

  group('the window', () {
    late List<MethodCall> calls;
    setUp(() => calls = []);

    void answer(Future<Object?> Function(MethodCall) handler) {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(ChannelSecureWindow.channel, handler);
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          ChannelSecureWindow.channel,
          null,
        ),
      );
    }

    Future<AppData?> openWith({required bool lockEnabled}) async {
      final db = testDb();
      addTearDown(db.close);
      await SettingsRepository(db)
          .update((s) => s.copyWith(lockEnabled: lockEnabled));
      return openAppData(() => db);
    }

    test('is hidden before the app is shown', () async {
      answer((call) async => calls.add(call));
      expect(await openWith(lockEnabled: true), isNotNull);
      expect(calls.single.method, 'setSecure');
      expect(calls.single.arguments, true);
    });

    test('is left alone when the lock is off', () async {
      answer((call) async => calls.add(call));
      expect(await openWith(lockEnabled: false), isNotNull);
      expect(calls, isEmpty);
    });

    test('that cannot be hidden does not stop the app', () async {
      final errors = <Object>[];
      final onError = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      addTearDown(() => FlutterError.onError = onError);
      answer((_) => throw PlatformException(code: 'broken'));
      expect(await openWith(lockEnabled: true), isNotNull);
      expect(errors, hasLength(1));
    });
  });

  group('the lock of the phone', () {
    final l = AppLocalizationsAr();

    Future<AuthResult> ask(_Plugin plugin) =>
        LocalDeviceAuth(plugin).authenticate(l);

    test(
      'takes the PIN too, and is asked in the language of the app',
      () async {
        final plugin = _Plugin(() => true);
        expect(await ask(plugin), AuthResult.success);
        expect(plugin.biometricOnly, isFalse);
        // Otherwise the plugin shows the prompt again on every return.
        expect(plugin.persistAcrossBackgrounding, isFalse);
        expect(plugin.reason, l.lockHint);
        final messages = plugin.messages!
            .whereType<AndroidAuthMessages>()
            .single;
        expect(messages.signInTitle, l.lockPromptTitle);
        expect(messages.signInHint, isNotNull);
        expect(messages.cancelButton, l.cancel);
      },
    );

    test('is unavailable without a screen lock, and not asked', () async {
      final plugin = _Plugin(() => true)..supported = [false];
      expect(await ask(plugin), AuthResult.unavailable);
      expect(plugin.reason, isNull);
    });

    test('is unavailable when the screen lock is gone by the end', () async {
      final plugin = _Plugin(
        () => throw const LocalAuthException(
          code: LocalAuthExceptionCode.unknownError,
        ),
      )..supported = [true, false];
      expect(await ask(plugin), AuthResult.unavailable);
    });

    test('is unavailable when the phone has no credentials', () async {
      final plugin = _Plugin(
        () => throw const LocalAuthException(
          code: LocalAuthExceptionCode.noCredentialsSet,
        ),
      );
      expect(await ask(plugin), AuthResult.unavailable);
    });

    for (final code in [
      LocalAuthExceptionCode.userCanceled,
      LocalAuthExceptionCode.temporaryLockout,
      LocalAuthExceptionCode.biometricLockout,
      LocalAuthExceptionCode.noBiometricsEnrolled,
      LocalAuthExceptionCode.uiUnavailable,
    ]) {
      test('${code.name} is a failure', () async {
        final plugin = _Plugin(() => throw LocalAuthException(code: code));
        expect(await ask(plugin), AuthResult.failed);
      });
    }

    // Anything else would open the app to anyone when the plugin breaks.
    test('an unknown error is a failure', () async {
      final errors = <Object>[];
      final onError = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      addTearDown(() => FlutterError.onError = onError);

      final broken = PlatformException(code: 'channel-error');
      expect(await ask(_Plugin(() => throw broken)), AuthResult.failed);
      expect(
        await ask(_Plugin(() => true)..supportError = broken),
        AuthResult.failed,
      );
      expect(errors, [broken, broken]);
    });
  });

  screenMatrix(
    'lock',
    location: '/',
    seed: _seedLocked,
    auth: () => FakeDeviceAuth(answer: AuthResult.failed),
  );
  screenMatrix(
    'settings_lock_on',
    location: '/settings',
    height: 1084,
    seed: _seedLocked,
  );

  testWidgets('the page of the lock is in the language of the app', (t) async {
    await pumpApp(
      t,
      lang: 'en',
      seed: _seedLocked,
      auth: FakeDeviceAuth(answer: AuthResult.failed),
    );
    final l = AppLocalizations.of(t.element(find.text('Msrofy is locked')));
    expect(l.localeName, 'en');
    expect(find.byType(MsrofyApp), findsOneWidget);
    expect(find.text('Unlock'), findsOneWidget);
  });
}

/// The plugin, without a phone.
class _Plugin extends Fake implements LocalAuthentication {
  _Plugin(this.answer);

  final bool Function() answer;

  /// The answers of [isDeviceSupported], the last of which stays.
  List<bool> supported = [true];
  Object? supportError;

  String? reason;
  bool? biometricOnly;
  bool? persistAcrossBackgrounding;
  Iterable<AuthMessages>? messages;

  @override
  Future<bool> isDeviceSupported() async {
    if (supportError case final error?) throw error;
    return supported.length > 1 ? supported.removeAt(0) : supported.single;
  }

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async {
    reason = localizedReason;
    messages = authMessages;
    this.biometricOnly = biometricOnly;
    this.persistAcrossBackgrounding = persistAcrossBackgrounding;
    return answer();
  }
}
