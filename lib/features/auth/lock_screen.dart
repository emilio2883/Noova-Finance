import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../../theme/app_radii.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';
import '../../data/services/pin_lockout.dart';

/// PIN/biometric lock screen (US8 / spec 011).
///
/// No longer compares a clear PIN: it receives an injectable [verifyPin]
/// (backed by [PinHasher.verify] or the legacy compatibility path), the PIN
/// [pinLength] from the credential, and the persisted [initialLockout] state.
/// The KDF runs off the UI isolate inside [verifyPin]; this widget shows a
/// brief "verifying" state and a lockout countdown derived from an absolute
/// deadline (FR-013). Biometrics (ADR-009) is preserved.
class LockScreen extends StatefulWidget {
  /// Verifies the entered PIN (off UI thread). Returns true on success.
  final Future<bool> Function(String pin) verifyPin;

  /// Number of PIN digits (from the credential's `len`), drives dots/submit.
  final int pinLength;

  /// Called after a successful unlock.
  final void Function() onUnlocked;

  /// Persisted lockout evaluated by [LockGate] at mount.
  final LockoutSnapshot? initialLockout;

  /// Persists a failed attempt and returns the refreshed lockout snapshot so
  /// the UI can show the countdown without re-reading storage itself.
  final Future<LockoutSnapshot?> Function()? onFailure;

  /// Persists a successful unlock (resets counter/lockout).
  final Future<void> Function()? onSuccess;

  /// Si es `true`, se ofrece desbloqueo biométrico además del PIN (FR-008).
  final bool biometricEnabled;

  /// Autenticador biométrico inyectable (DI) para tests.
  final Future<bool> Function()? authenticateBiometric;

  /// Reloj inyectable para tests (por defecto `DateTime.now`).
  final DateTime Function()? clock;

  const LockScreen({
    super.key,
    required this.verifyPin,
    required this.pinLength,
    required this.onUnlocked,
    this.initialLockout,
    this.onFailure,
    this.onSuccess,
    this.biometricEnabled = false,
    this.authenticateBiometric,
    this.clock,
  });

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _entered = '';
  bool _verifying = false;
  bool _locked = false;
  DateTime? _lockoutUntil;
  Timer? _timer;
  int _remainingSeconds = 0;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    final lo = widget.initialLockout;
    if (lo != null && lo.locked && lo.remaining > Duration.zero) {
      _locked = true;
      _lockoutUntil = _now().add(lo.remaining);
      _remainingSeconds = lo.remaining.inSeconds;
      _startTimer();
    }
    // Biometric priority: prompt automatically when enabled and not locked.
    if (widget.biometricEnabled && !_locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onBiometricTap();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final until = _lockoutUntil;
    if (until == null) {
      _timer?.cancel();
      return;
    }
    final remaining = until.difference(_now());
    if (remaining.inSeconds <= 0) {
      _timer?.cancel();
      setState(() {
        _locked = false;
        _remainingSeconds = 0;
        _lockoutUntil = null;
      });
    } else {
      setState(() => _remainingSeconds = remaining.inSeconds);
    }
  }

  void _applyLockout(LockoutSnapshot? snap) {
    if (snap != null && snap.locked && snap.remaining > Duration.zero) {
      setState(() {
        _locked = true;
        _lockoutUntil = _now().add(snap.remaining);
        _remainingSeconds = snap.remaining.inSeconds;
      });
      _startTimer();
    }
  }

  void _onDigit(int digit) {
    if (_locked || _verifying) return;
    HapticFeedback.lightImpact();
    setState(() => _entered += digit.toString());
    if (_entered.length >= widget.pinLength) {
      _verify();
    }
  }

  Future<void> _verify() async {
    final entered = _entered;
    setState(() => _verifying = true);

    bool ok = false;
    try {
      ok = await widget.verifyPin(entered);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;

    if (ok) {
      final onSuccess = widget.onSuccess;
      if (onSuccess != null) {
        try {
          await onSuccess();
        } catch (_) {
          // Resetting lockout is best-effort; never block a valid unlock.
        }
      }
      if (!mounted) return;
      widget.onUnlocked();
    } else {
      LockoutSnapshot? snap;
      final onFailure = widget.onFailure;
      if (onFailure != null) {
        try {
          snap = await onFailure();
        } catch (_) {
          snap = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _entered = '';
        _verifying = false;
      });
      _applyLockout(snap);
    }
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
  /// `onUnlocked` callback as the PIN; on failure/cancel stays.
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
      onPressed: (_locked || _verifying) ? null : _onBiometricTap,
      icon: const Icon(Icons.fingerprint, size: 22),
      label: Text(l10n.lockBiometricUnlock),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String statusText;
    if (_locked) {
      statusText = l10n.lockTooManyAttempts(_remainingSeconds);
    } else if (_verifying) {
      statusText = l10n.lockVerifying;
    } else {
      statusText = l10n.lockEnterPin;
    }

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
                Text(statusText, style: const TextStyle(fontSize: 16)),
                if (_verifying) ...[
                  const SizedBox(height: 12),
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
                const SizedBox(height: 24),
                // PIN dots (length from the credential, never the stored string)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.pinLength,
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

  bool get _inputDisabled => _locked || _verifying;

  Widget _keyButton(BuildContext context, int digit) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: _inputDisabled ? null : () => _onDigit(digit),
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
        onTap: _inputDisabled || _entered.isEmpty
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
