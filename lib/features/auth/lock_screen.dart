import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../../theme/app_radii.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

/// PIN/biometric lock screen (US8). 3 strikes -> 30s cooldown.
class LockScreen extends StatefulWidget {
  final String pinHash;
  final void Function() onUnlocked;

  /// Si es `true`, se ofrece desbloqueo biométrico además del PIN (FR-008).
  /// Hoy `AppSettings.biometricEnabled` es siempre `false` en producción; esta
  /// ruta queda cableada e inerte hasta que exista la pantalla de activación.
  final bool biometricEnabled;

  /// Autenticador inyectable (DI) para tests. Si es `null`, se usa
  /// `local_auth` en runtime real. Los tests inyectan un `Future<bool>`
  /// sin tocar el platform channel.
  final Future<bool> Function()? authenticateBiometric;

  const LockScreen({
    super.key,
    required this.pinHash,
    required this.onUnlocked,
    this.biometricEnabled = false,
    this.authenticateBiometric,
  });

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _entered = '';
  int _strikes = 0;
  bool _locked = false;
  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _onDigit(int digit) {
    if (_locked) return;
    HapticFeedback.lightImpact();
    setState(() => _entered += digit.toString());
    if (_entered.length == widget.pinHash.length) {
      _verify();
    }
  }

  Future<void> _verify() async {
    if (_entered == widget.pinHash) {
      widget.onUnlocked();
    } else {
      setState(() {
        _strikes++;
        _entered = '';
      });
      if (_strikes >= 3) {
        _startCooldown();
      }
    }
  }

  void _startCooldown() {
    setState(() {
      _locked = true;
      _cooldownSeconds = 30;
    });
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _cooldownSeconds--);
      if (_cooldownSeconds <= 0) {
        t.cancel();
        setState(() {
          _locked = false;
          _strikes = 0;
        });
      }
    });
  }

  /// Default biometric prompt using `local_auth` (runtime only; never hit in
  /// tests, which inject `authenticateBiometric`). Fails closed (returns false).
  Future<bool> _defaultBiometric(String reason) async {
    try {
      final localAuth = LocalAuthentication();
      if (!await localAuth.canCheckBiometrics) return false;
      return await localAuth.authenticate(localizedReason: reason);
    } catch (_) {
      return false;
    }
  }

  /// Handles the biometric unlock button. On success invokes the same
  /// `onUnlocked` callback as the PIN (→ Inicio, FR-008); on failure/cancel stays.
  Future<void> _onBiometricTap() async {
    final l10n = AppLocalizations.of(context);
    final auth = widget.authenticateBiometric ??
        () => _defaultBiometric(l10n.lockBiometricReason);
    bool ok = false;
    try {
      ok = await auth();
    } catch (_) {
      ok = false;
    }
    if (ok && mounted) widget.onUnlocked();
  }

  Widget _biometricButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      key: const Key('lock-biometric-button'),
      onPressed: _locked ? null : _onBiometricTap,
      icon: const Icon(Icons.fingerprint, size: 22),
      label: Text(l10n.lockBiometricUnlock),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline,
                    size: 48, color: context.app.colors.primary),
                const SizedBox(height: 16),
                Text(
                  _locked
                      ? l10n.lockWaitSeconds(_cooldownSeconds)
                      : l10n.lockEnterPin,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                // PIN dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.pinHash.length,
                    (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _entered.length
                            ? context.app.colors.primary
                            : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Keypad
                for (var row = 0; row < 3; row++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (i) {
                        final digit = row * 3 + i + 1;
                        return _keyButton(context, digit);
                      }),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 72),
                      _keyButton(context, 0),
                      _backspaceButton(),
                    ],
                  ),
                ),
                if (widget.biometricEnabled) ...[
                  const SizedBox(height: 24),
                  _biometricButton(context),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _keyButton(BuildContext context, int digit) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: _locked ? null : () => _onDigit(digit),
        borderRadius: AppRadii.standard.brPill,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          alignment: Alignment.center,
          child: Text(
            '$digit',
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  Widget _backspaceButton() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: _locked || _entered.isEmpty
            ? null
            : () => setState(
                () => _entered = _entered.substring(0, _entered.length - 1)),
        borderRadius: AppRadii.standard.brPill,
        child: const SizedBox(
          width: 64,
          height: 64,
          child: Icon(Icons.backspace_outlined, size: 24),
        ),
      ),
    );
  }
}
