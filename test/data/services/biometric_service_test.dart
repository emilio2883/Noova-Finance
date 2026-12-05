import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Test-only: plataforma fake del plugin; `local_auth` la trae de forma
// transitiva. Se importa aquí para inyectar `LocalAuthPlatform.instance`.
// ignore: depend_on_referenced_packages
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:noova_finance/data/services/biometric_service.dart';

/// Fake de la plataforma `local_auth` (ADR-012): permite simular soporte,
/// enrolamiento, éxito/fallo y errores de `PlatformException` sin el canal
/// nativo. Se inyecta vía `LocalAuthPlatform.instance`, de modo que el
/// [BiometricService] real (que usa `LocalAuthentication`) se ejercita.
class _FakeAuthPlatform extends LocalAuthPlatform {
  _FakeAuthPlatform({
    this.supported = true,
    this.enrolled = const <BiometricType>[],
    this.authenticateResult = true,
    this.throwOnStatus = false,
    this.throwOnAuthenticate = false,
  });

  final bool supported;
  final List<BiometricType> enrolled;
  final bool authenticateResult;
  final bool throwOnStatus;
  final bool throwOnAuthenticate;

  int authenticateCalls = 0;

  @override
  Future<bool> deviceSupportsBiometrics() async {
    if (throwOnStatus) {
      throw PlatformException(code: 'NotAvailable');
    }
    return supported;
  }

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async {
    if (throwOnStatus) {
      throw PlatformException(code: 'NotAvailable');
    }
    return enrolled;
  }

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    authenticateCalls++;
    if (throwOnAuthenticate) {
      throw PlatformException(code: 'LockedOut');
    }
    return authenticateResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void usePlatform(_FakeAuthPlatform platform) {
    LocalAuthPlatform.instance = platform;
  }

  final sut = BiometricService();

  group('BiometricService.status', () {
    test('sin hardware ni enrolamiento ⇒ unsupported', () async {
      usePlatform(_FakeAuthPlatform(
          supported: false, enrolled: const <BiometricType>[]));
      expect(await sut.status(), BiometricStatus.unsupported);
    });

    test('hardware presente sin enrolamiento ⇒ supportedNotEnrolled', () async {
      usePlatform(_FakeAuthPlatform(
          supported: true, enrolled: const <BiometricType>[]));
      expect(await sut.status(), BiometricStatus.supportedNotEnrolled);
    });

    test('hardware + huella enrolada ⇒ supportedEnrolled', () async {
      usePlatform(_FakeAuthPlatform(
          supported: true, enrolled: const [BiometricType.fingerprint]));
      expect(await sut.status(), BiometricStatus.supportedEnrolled);
    });

    test('PlatformException ⇒ unknown (falla cerrada)', () async {
      usePlatform(_FakeAuthPlatform(throwOnStatus: true));
      expect(await sut.status(), BiometricStatus.unknown);
    });
  });

  group('BiometricService.authenticate', () {
    test('éxito del SO ⇒ true', () async {
      usePlatform(_FakeAuthPlatform(
          supported: true,
          enrolled: const [BiometricType.fingerprint],
          authenticateResult: true));
      expect(await sut.authenticate('motivo'), isTrue);
    });

    test('cancelación/fallo del SO ⇒ false', () async {
      usePlatform(_FakeAuthPlatform(
          supported: true,
          enrolled: const [BiometricType.fingerprint],
          authenticateResult: false));
      expect(await sut.authenticate('motivo'), isFalse);
    });

    test('PlatformException (LockedOut) ⇒ false sin propagar', () async {
      usePlatform(_FakeAuthPlatform(
          supported: true,
          enrolled: const [BiometricType.fingerprint],
          throwOnAuthenticate: true));
      expect(await sut.authenticate('motivo'), isFalse);
    });

    test('sin soporte biométrico ⇒ false sin invocar el prompt', () async {
      final platform = _FakeAuthPlatform(supported: false);
      usePlatform(platform);
      expect(await sut.authenticate('motivo'), isFalse);
      expect(platform.authenticateCalls, 0);
    });
  });
}
