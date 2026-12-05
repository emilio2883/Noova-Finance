import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Capacidad biométrica derivada del dispositivo (no persistida).
///
/// - [supportedEnrolled]: hay hardware biométrico **y** al menos una huella/rostro
///   registrados en el SO → se puede ofrecer/activar la biometría.
/// - [supportedNotEnrolled]: hay hardware pero **sin** enrolamiento → no activable,
///   se explica al usuario que registre una huella/rostro.
/// - [unsupported]: no hay hardware biométrico (o el SO no puede comprobarlo).
/// - [unknown]: el plugin lanzó un error técnico; se trata como no disponible.
enum BiometricStatus {
  supportedEnrolled,
  supportedNotEnrolled,
  unsupported,
  unknown,
}

/// Seam único sobre `local_auth` (ADR-012).
///
/// Encapsula la disponibilidad y la autenticación biométrica para poder
/// *mockear* el plugin en tests y compartir el mapeo de errores entre el toggle
/// de Ajustes y el `LockScreen`. **Falla cerrada**: cualquier error del plugin
/// se traduce en "no disponible" / `false`, nunca en un desbloqueo/activación.
class BiometricService {
  final LocalAuthentication _auth;

  BiometricService([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  /// Resuelve la capacidad biométrica actual consultando el SO.
  Future<BiometricStatus> status() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final available = await _auth.getAvailableBiometrics();
      if (!canCheck && available.isEmpty) return BiometricStatus.unsupported;
      if (available.isEmpty) return BiometricStatus.supportedNotEnrolled;
      return BiometricStatus.supportedEnrolled;
    } on PlatformException {
      return BiometricStatus.unknown;
    } catch (_) {
      // Cualquier otro fallo (p. ej. MissingPluginException en entornos sin
      // plataforma) se trata como no disponible: nunca habilitar a ciegas.
      return BiometricStatus.unknown;
    }
  }

  /// Ejecuta el *prompt* biométrico del SO. Devuelve `true` solo si el usuario
  /// autentica con éxito. Falla cerrada ante cualquier `PlatformException`
  /// (`NotAvailable`, `NotEnrolled`, `PasscodeNotSet`, `LockedOut`, …).
  Future<bool> authenticate(String reason) async {
    try {
      if (!await _auth.canCheckBiometrics) return false;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
