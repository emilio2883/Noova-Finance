import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/data/services/biometric_service.dart';
import 'package:noova_finance/features/settings/screens/settings_security_screen.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

/// Repo en memoria para no depender de Isar en el widget test.
class _FakeSettingsRepo implements SettingsRepository {
  AppSettings settings;
  _FakeSettingsRepo(this.settings);

  @override
  Future<AppSettings> get() async => settings;

  @override
  Future<void> update(AppSettings s) async => settings = s;
}

/// Fake del seam biométrico (ADR-012) para controlar estado y resultado.
class _FakeBiometric implements BiometricService {
  _FakeBiometric({required this.statusValue, required this.authResult});

  final BiometricStatus statusValue;
  final bool authResult;
  int statusCalls = 0;
  int authCalls = 0;

  @override
  Future<BiometricStatus> status() async {
    statusCalls++;
    return statusValue;
  }

  @override
  Future<bool> authenticate(String reason) async {
    authCalls++;
    return authResult;
  }
}

Future<void> _frames(WidgetTester tester, [int n = 10]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _pumpSecurity(
  WidgetTester tester, {
  required _FakeSettingsRepo repo,
  required _FakeBiometric biometric,
}) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepoProvider.overrideWith((ref) async => repo),
        biometricServiceProvider.overrideWithValue(biometric),
      ],
      child: MaterialApp(
        theme: NoovaTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const SettingsSecurityScreen(),
      ),
    ),
  );
  await _frames(tester);
}

SwitchListTile _switch(WidgetTester tester) => tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('settings_biometric_switch')),
    );

void main() {
  group('Ajustes → General → Seguridad — toggle biométrico', () {
    testWidgets(
        'sin PIN ⇒ deshabilitado con "Configura un PIN primero" '
        '(FR-002) y no consulta el plugin', (tester) async {
      final repo = _FakeSettingsRepo(AppSettings());
      final bio = _FakeBiometric(
          statusValue: BiometricStatus.supportedEnrolled, authResult: true);
      await _pumpSecurity(tester, repo: repo, biometric: bio);

      expect(find.byKey(const ValueKey('settings_biometric_switch')),
          findsOneWidget);
      expect(_switch(tester).onChanged, isNull);
      expect(find.textContaining('Configura un PIN'), findsOneWidget);
      // Sin PIN no se sondea la capacidad biométrica.
      expect(bio.statusCalls, 0);
    });

    testWidgets('sin soporte ⇒ deshabilitado con explicación (FR-003/008)',
        (tester) async {
      final repo = _FakeSettingsRepo(AppSettings(pinHash: 'x'));
      final bio = _FakeBiometric(
          statusValue: BiometricStatus.unsupported, authResult: false);
      await _pumpSecurity(tester, repo: repo, biometric: bio);

      expect(_switch(tester).onChanged, isNull);
      expect(find.textContaining('no admite biometría'), findsOneWidget);
    });

    testWidgets(
        'sin enrolamiento ⇒ deshabilitado pidiendo registrar huella '
        '(FR-003/008)', (tester) async {
      final repo = _FakeSettingsRepo(AppSettings(pinHash: 'x'));
      final bio = _FakeBiometric(
          statusValue: BiometricStatus.supportedNotEnrolled, authResult: false);
      await _pumpSecurity(tester, repo: repo, biometric: bio);

      expect(_switch(tester).onChanged, isNull);
      expect(find.textContaining('huella o rostro'), findsOneWidget);
    });

    testWidgets('activar con soporte + auth OK ⇒ persiste true (FR-004)',
        (tester) async {
      final repo = _FakeSettingsRepo(AppSettings(pinHash: 'x'));
      final bio = _FakeBiometric(
          statusValue: BiometricStatus.supportedEnrolled, authResult: true);
      await _pumpSecurity(tester, repo: repo, biometric: bio);

      expect(_switch(tester).onChanged, isNotNull);
      await tester.tap(find.byKey(const ValueKey('settings_biometric_switch')));
      await _frames(tester);

      expect(bio.authCalls, 1);
      expect(repo.settings.biometricEnabled, isTrue);
      expect(_switch(tester).value, isTrue);
    });

    testWidgets('activar cancelado/fallido ⇒ NO persiste y avisa (FR-005/019)',
        (tester) async {
      final repo = _FakeSettingsRepo(AppSettings(pinHash: 'x'));
      final bio = _FakeBiometric(
          statusValue: BiometricStatus.supportedEnrolled, authResult: false);
      await _pumpSecurity(tester, repo: repo, biometric: bio);

      await tester.tap(find.byKey(const ValueKey('settings_biometric_switch')));
      await _frames(tester);

      expect(repo.settings.biometricEnabled, isFalse);
      expect(_switch(tester).value, isFalse);
      expect(find.textContaining('No se pudo activar'), findsOneWidget);
    });

    testWidgets('desactivar ⇒ persiste false sin nueva autenticación (FR-006)',
        (tester) async {
      final repo =
          _FakeSettingsRepo(AppSettings(pinHash: 'x', biometricEnabled: true));
      final bio = _FakeBiometric(
          statusValue: BiometricStatus.supportedEnrolled, authResult: true);
      await _pumpSecurity(tester, repo: repo, biometric: bio);

      expect(_switch(tester).value, isTrue);
      await tester.tap(find.byKey(const ValueKey('settings_biometric_switch')));
      await _frames(tester);

      expect(repo.settings.biometricEnabled, isFalse);
      expect(bio.authCalls, 0);
      expect(_switch(tester).value, isFalse);
    });

    testWidgets(
        'flag true restaurado en dispositivo sin soporte ⇒ se '
        'reconcilia a OFF deshabilitado (FR-020)', (tester) async {
      final repo =
          _FakeSettingsRepo(AppSettings(pinHash: 'x', biometricEnabled: true));
      final bio = _FakeBiometric(
          statusValue: BiometricStatus.unsupported, authResult: true);
      await _pumpSecurity(tester, repo: repo, biometric: bio);

      expect(_switch(tester).value, isFalse);
      expect(_switch(tester).onChanged, isNull);
    });
  });
}
