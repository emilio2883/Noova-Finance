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
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/features/auth/lock_screen.dart';

/// Fake settings repo so `LockGate` gets a PIN hash without a real database.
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

void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
  });

  group('LockScreen (US4: desbloqueo)', () {
    testWidgets('PIN correcto invoca onUnlocked', (tester) async {
      var unlocked = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: NoovaTheme.lightTheme,
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: LockScreen(
              pinHash: '1234',
              onUnlocked: () => unlocked = true,
            ),
          ),
        ),
      );

      await _enterPin(tester, '1234');
      await _frames(tester);

      expect(unlocked, isTrue);
    });

    testWidgets('PIN erróneo NO invoca onUnlocked', (tester) async {
      var unlocked = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: NoovaTheme.lightTheme,
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: LockScreen(
              pinHash: '1234',
              onUnlocked: () => unlocked = true,
            ),
          ),
        ),
      );

      await _enterPin(tester, '9999');
      await _frames(tester);

      expect(unlocked, isFalse);
      // La pantalla de bloqueo sigue visible.
      expect(find.byType(LockScreen), findsOneWidget);
    });
  });

  group('LockScreen — biometría (FR-008)', () {
    Widget wrap({
      required bool enabled,
      required Future<bool> Function() authenticate,
      required VoidCallback onUnlocked,
    }) {
      return MaterialApp(
        theme: NoovaTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: LockScreen(
            pinHash: '1234',
            onUnlocked: onUnlocked,
            biometricEnabled: enabled,
            authenticateBiometric: authenticate,
          ),
        ),
      );
    }

    testWidgets('biometricEnabled=true + auth ok invoca onUnlocked',
        (tester) async {
      var unlocked = false;
      await tester.pumpWidget(wrap(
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
      await tester.pumpWidget(wrap(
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
      await tester.pumpWidget(wrap(
        enabled: false,
        authenticate: () async => true,
        onUnlocked: () {},
      ));
      await _frames(tester);

      expect(find.byKey(const Key('lock-biometric-button')), findsNothing);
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
      // Con PIN configurado el arranque redirige a /lock; lo fijamos explícito.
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
  });
}
