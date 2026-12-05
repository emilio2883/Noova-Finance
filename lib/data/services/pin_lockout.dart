import '../models/app_settings.dart';
import '../repositories/settings_repo.dart';

/// Snapshot of the persisted lockout state, evaluated at a given wall-clock
/// time. `remaining` is derived from the absolute `pinLockoutUntil`, never from
/// a relative counter that resets when the widget is recreated (FR-013).
class LockoutSnapshot {
  final bool locked;
  final Duration remaining;
  final int attempts;

  const LockoutSnapshot({
    required this.locked,
    required this.remaining,
    required this.attempts,
  });

  static const LockoutSnapshot none = LockoutSnapshot(
    locked: false,
    remaining: Duration.zero,
    attempts: 0,
  );
}

/// Persistent PIN lockout policy: N consecutive failures trigger an escalating
/// backoff that survives process/device restarts (FR-011 / FR-012).
///
/// The state lives in `AppSettings.pinFailedAttempts` / `pinLockoutUntil`. Pass
/// a [SettingsRepository] to persist automatically; without it the methods are
/// pure and return the mutated settings for the caller to persist.
class PinLockout {
  final SettingsRepository? repo;

  const PinLockout({this.repo});

  /// Consecutive failures that trigger the first lockout.
  static const int kMaxAttempts = 5;

  /// Escalating backoff applied at/after the Nth failure (capped at the last).
  static const List<Duration> kBackoff = <Duration>[
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 5),
    Duration(minutes: 15),
    Duration(minutes: 30),
  ];

  /// Evaluates the persisted state at [now].
  LockoutSnapshot evaluate(AppSettings s, DateTime now) {
    final attempts = s.pinFailedAttempts ?? 0;
    final until = s.pinLockoutUntil;
    if (until != null && until.isAfter(now)) {
      return LockoutSnapshot(
        locked: true,
        remaining: until.difference(now),
        attempts: attempts,
      );
    }
    return LockoutSnapshot(
      locked: false,
      remaining: Duration.zero,
      attempts: attempts,
    );
  }

  /// Registers a failed attempt; arms the backoff once the threshold is hit.
  Future<AppSettings> recordFailure(AppSettings s, DateTime now) async {
    final attempts = (s.pinFailedAttempts ?? 0) + 1;
    s.pinFailedAttempts = attempts;
    if (attempts >= kMaxAttempts) {
      var step = attempts - kMaxAttempts;
      if (step < 0) step = 0;
      if (step >= kBackoff.length) step = kBackoff.length - 1;
      s.pinLockoutUntil = now.add(kBackoff[step]);
    }
    if (repo != null) await repo!.update(s);
    return s;
  }

  /// Clears the counter and lockout (successful unlock / PIN change / disable).
  Future<AppSettings> recordSuccess(AppSettings s) async {
    s.pinFailedAttempts = 0;
    s.pinLockoutUntil = null;
    if (repo != null) await repo!.update(s);
    return s;
  }
}
