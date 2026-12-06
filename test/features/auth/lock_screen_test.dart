import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/router.dart';
import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/services/pin_hasher.dart';
import 'package:noova_finance/data/services/pin_lockout.dart';
import 'package:noova_finance/data/services/biometric_service.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/features/auth/lock_screen.dart';

/// Fake del seam biométrico para el cableado de `LockGate`.
class _FakeBiometric implements BiometricService {
  const _FakeBiometric();

  @override
  Future<BiometricStatus> status() async => BiometricStatus.supportedEnrolled;

  @override
  Future<bool> authenticate(String reason) async => true;
}

/// Fake que siempre falla la autenticación (para verificar que un fallo
/// biométrico NO otorga acceso: la seguridad no se relaja).
class _FailingBiometric implements BiometricService {
  const _FailingBiometric();

  @override
  Future<BiometricStatus> status() async => BiometricStatus.supportedEnrolled;

  @override
  Future<bool> authenticate(String reason) async => false;
}

/// Fake settings repo so `LockGate` gets settings without a real database.
/// It persists mutations in-memory so lockout state survives within a test.
class _FakeSettingsRepo implements SettingsRepository {
  AppSettings _settings;
  _FakeSettingsRepo(this._settings);

  @override
  Future<AppSettings> get() async => _settings;

  @override
  Future<void> update(AppSettings s) async => _settings = s;
}

Future<void> _frames(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _enterPin(WidgetTester tester, String pin) async {
  for (final ch in pin.split('')) {
    await tester.tap(find.text(ch));
    await tester.pump();
  }
}

String _path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: NoovaTheme.lightTheme,
    locale: const Locale('es'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
    // Keep any opportunistic legacy→v2 re-hash fast in tests.
    PinHasher.targetIterations = 1000;
  });

  group('LockScreen (US4: desbloqueo)', () {
    testWidgets('PIN correcto invoca onUnlocked', (tester) async {
      var unlocked = false;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async => pin == '1234',
        pinLength: 4,
        onUnlocked: () => unlocked = true,
      )));

      await _enterPin(tester, '1234');
      await _frames(tester);

      expect(unlocked, isTrue);
    });

    testWidgets('PIN erróneo NO invoca onUnlocked', (tester) async {
      var unlocked = false;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async => pin == '1234',
        pinLength: 4,
        onUnlocked: () => unlocked = true,
      )));

      await _enterPin(tester, '9999');
      await _frames(tester);

      expect(unlocked, isFalse);
      expect(find.byType(LockScreen), findsOneWidget);
    });
  });

  group('LockScreen — longitud por credencial (FR-008)', () {
    testWidgets('pinLength=6 auto-envía solo a los 6 dígitos', (tester) async {
      var verifies = 0;
      var unlocked = false;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async {
          verifies++;
          return pin == '123456';
        },
        pinLength: 6,
        onUnlocked: () => unlocked = true,
      )));

      // 4 digits must NOT trigger verification (length is 6, not stored string).
      await _enterPin(tester, '1234');
      await _frames(tester);
      expect(verifies, 0);
      expect(unlocked, isFalse);

      await _enterPin(tester, '56');
      await _frames(tester);
      expect(verifies, 1);
      expect(unlocked, isTrue);
    });
  });

  group('LockScreen — estado "verificando" (FR-005)', () {
    testWidgets('muestra spinner y deshabilita teclado mientras verifica',
        (tester) async {
      var unlocked = false;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) =>
            Future<bool>.delayed(const Duration(milliseconds: 200), () => true),
        pinLength: 4,
        onUnlocked: () => unlocked = true,
      )));

      await _enterPin(tester, '1234');
      await tester.pump(const Duration(milliseconds: 50)); // mid-verification

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.textContaining('Verificando'), findsOneWidget);
      expect(unlocked, isFalse);

      await tester.pump(const Duration(milliseconds: 200)); // completes
      await _frames(tester);
      expect(unlocked, isTrue);
    });
  });

  group('LockScreen — lockout persistente (FR-011/012/013)', () {
    testWidgets('lockout vigente: teclado deshabilitado y cuenta atrás visible',
        (tester) async {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      var verifies = 0;
      var unlocked = false;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async {
          verifies++;
          return pin == '1234';
        },
        pinLength: 4,
        onUnlocked: () => unlocked = true,
        clock: () => now,
        initialLockout: const LockoutSnapshot(
          locked: true,
          remaining: Duration(seconds: 30),
          attempts: 5,
        ),
      )));
      await tester.pump();

      // Countdown visible, keypad disabled (tapping does not verify).
      expect(find.textContaining('30'), findsOneWidget);
      await _enterPin(tester, '1234');
      await _frames(tester);
      expect(verifies, 0);
      expect(unlocked, isFalse);

      // Advance past the absolute deadline: keypad re-enables.
      for (var i = 0; i < 31; i++) {
        now = now.add(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.textContaining('30'), findsNothing);

      await _enterPin(tester, '1234');
      await _frames(tester);
      expect(unlocked, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('onFailure devuelve snapshot bloqueado → muestra cuenta atrás',
        (tester) async {
      var unlocked = false;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async => false,
        pinLength: 4,
        onUnlocked: () => unlocked = true,
        clock: () => DateTime(2026, 1, 1, 12, 0, 0),
        onFailure: () async => const LockoutSnapshot(
          locked: true,
          remaining: Duration(seconds: 30),
          attempts: 5,
        ),
      )));

      await _enterPin(tester, '0000');
      await _frames(tester);

      expect(unlocked, isFalse);
      expect(find.textContaining('30'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('LockScreen — biometría (FR-008)', () {
    Widget biometric({
      required bool enabled,
      required Future<bool> Function() authenticate,
      required VoidCallback onUnlocked,
    }) {
      return _wrap(LockScreen(
        verifyPin: (pin) async => pin == '1234',
        pinLength: 4,
        onUnlocked: onUnlocked,
        biometricEnabled: enabled,
        authenticateBiometric: authenticate,
      ));
    }

    testWidgets('biometricEnabled=true + auth ok invoca onUnlocked',
        (tester) async {
      var unlocked = false;
      await tester.pumpWidget(biometric(
        enabled: true,
        authenticate: () async => true,
        onUnlocked: () => unlocked = true,
      ));
      await _frames(tester);

      final btn = find.byKey(const Key('lock-biometric-button'));
      expect(btn, findsOneWidget);

      await tester.tap(btn);
      await _frames(tester);

      expect(unlocked, isTrue);
    });

    testWidgets('biometricEnabled=true + auth falla permanece en /lock',
        (tester) async {
      var unlocked = false;
      await tester.pumpWidget(biometric(
        enabled: true,
        authenticate: () async => false,
        onUnlocked: () => unlocked = true,
      ));
      await _frames(tester);

      await tester.tap(find.byKey(const Key('lock-biometric-button')));
      await _frames(tester);

      expect(unlocked, isFalse);
      expect(find.byType(LockScreen), findsOneWidget);
    });

    testWidgets('biometricEnabled=false NO ofrece biometría', (tester) async {
      await tester.pumpWidget(biometric(
        enabled: false,
        authenticate: () async => true,
        onUnlocked: () {},
      ));
      await _frames(tester);

      expect(find.byKey(const Key('lock-biometric-button')), findsNothing);
    });
  });

  group('LockScreen — biometría no salta lockout (FR-012/013)', () {
    testWidgets(
        'lockout vigente ⇒ botón biométrico deshabilitado y no '
        'desbloquea (no bypass)', (tester) async {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      var unlocked = false;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async => pin == '1234',
        pinLength: 4,
        onUnlocked: () => unlocked = true,
        clock: () => now,
        biometricEnabled: true,
        authenticateBiometric: () async => true,
        initialLockout: const LockoutSnapshot(
          locked: true,
          remaining: Duration(seconds: 30),
          attempts: 5,
        ),
      )));
      await tester.pump();

      final btnFinder = find.byKey(const Key('lock-biometric-button'));
      expect(btnFinder, findsOneWidget);
      expect(tester.widget<OutlinedButton>(btnFinder).onPressed, isNull);

      await tester.tap(btnFinder, warnIfMissed: false);
      await _frames(tester);
      expect(unlocked, isFalse);
      expect(find.byType(LockScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('fallo biométrico NO cuenta como fallo de PIN (FR-013)',
        (tester) async {
      var unlocked = false;
      var failures = 0;
      var successes = 0;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async => false,
        pinLength: 4,
        onUnlocked: () => unlocked = true,
        onFailure: () async {
          failures++;
          return null;
        },
        onSuccess: () async {
          successes++;
        },
        biometricEnabled: true,
        authenticateBiometric: () async => false,
      )));
      await _frames(tester);

      await tester.tap(find.byKey(const Key('lock-biometric-button')));
      await _frames(tester);

      expect(unlocked, isFalse);
      expect(failures, 0);
      expect(successes, 0);
      expect(find.byType(LockScreen), findsOneWidget);
    });

    testWidgets(
        'éxito biométrico desbloquea sin invocar onSuccess del PIN '
        '(FR-010/013)', (tester) async {
      var unlocked = false;
      var successes = 0;
      await tester.pumpWidget(_wrap(LockScreen(
        verifyPin: (pin) async => false,
        pinLength: 4,
        onUnlocked: () => unlocked = true,
        onSuccess: () async {
          successes++;
        },
        biometricEnabled: true,
        authenticateBiometric: () async => true,
      )));
      await _frames(tester);

      await tester.tap(find.byKey(const Key('lock-biometric-button')));
      await _frames(tester);

      expect(unlocked, isTrue);
      expect(successes, 0);
    });
  });

  group('LockGate sobre el router real (desbloquear→Inicio)', () {
    Future<GoRouter> pumpGate(WidgetTester tester) async {
      UnlockState.instance.pinRequired = true;
      UnlockState.instance.unlocked = false;
      final router = buildRouter();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            // Legacy clear PIN → LockGate uses the compatibility verify route.
            settingsRepoProvider.overrideWith(
                (ref) async => _FakeSettingsRepo(AppSettings(pinHash: '1234'))),
          ],
          child: MaterialApp.router(
            theme: NoovaTheme.lightTheme,
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      await _frames(tester);
      router.go('/lock');
      await _frames(tester);
      return router;
    }

    testWidgets('PIN correcto navega a /dashboard', (tester) async {
      final router = await pumpGate(tester);
      expect(_path(router), '/lock');
      expect(find.byType(LockScreen), findsOneWidget);

      await _enterPin(tester, '1234');
      await _frames(tester);

      expect(_path(router), '/dashboard');
    });

    testWidgets('PIN erróneo permanece en /lock (no navega a Inicio)',
        (tester) async {
      final router = await pumpGate(tester);
      expect(_path(router), '/lock');

      await _enterPin(tester, '0000');
      await _frames(tester);

      expect(_path(router), '/lock');
      expect(find.byType(LockScreen), findsOneWidget);
    });

    testWidgets('biometría activada + auth OK navega a /dashboard (FR-009/010)',
        (tester) async {
      UnlockState.instance.pinRequired = true;
      UnlockState.instance.unlocked = false;
      final router = buildRouter();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepoProvider.overrideWith((ref) async => _FakeSettingsRepo(
                AppSettings(pinHash: '1234', biometricEnabled: true))),
            biometricServiceProvider.overrideWithValue(_FakeBiometric()),
          ],
          child: MaterialApp.router(
            theme: NoovaTheme.lightTheme,
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      await _frames(tester);
      router.go('/lock');
      // Con PIN y biometría activada, el LockScreen dispara la biometría al
      // montar (prioridad biométrica, ADR-009). Auth OK ⇒ desbloquea y navega
      // a Inicio sin necesidad de pulsar el botón manualmente.
      await _frames(tester);
      expect(_path(router), '/dashboard');
      expect(UnlockState.instance.unlocked, isTrue);
    });

    testWidgets(
        'biometría activada + auth falla permanece en /lock (FR-012/013)',
        (tester) async {
      UnlockState.instance.pinRequired = true;
      UnlockState.instance.unlocked = false;
      final router = buildRouter();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepoProvider.overrideWith((ref) async => _FakeSettingsRepo(
                AppSettings(pinHash: '1234', biometricEnabled: true))),
            biometricServiceProvider.overrideWithValue(_FailingBiometric()),
          ],
          child: MaterialApp.router(
            theme: NoovaTheme.lightTheme,
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      await _frames(tester);
      router.go('/lock');
      await _frames(tester);
      // Un fallo biométrico no concede acceso: sigue bloqueado en /lock.
      expect(_path(router), '/lock');
      expect(find.byType(LockScreen), findsOneWidget);
      expect(UnlockState.instance.unlocked, isFalse);
    });
  });
}
