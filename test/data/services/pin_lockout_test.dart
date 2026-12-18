import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/data/services/pin_lockout.dart';

void main() {
  final now = DateTime(2026, 1, 1, 12, 0, 0);

  group('PinLockout policy (pure)', () {
    test('below N failures: no lockout', () async {
      var s = AppSettings()..id = 0;
      const lock = PinLockout();
      for (var i = 0; i < PinLockout.kMaxAttempts - 1; i++) {
        s = await lock.recordFailure(s, now);
      }
      expect(s.pinFailedAttempts, PinLockout.kMaxAttempts - 1);
      expect(s.pinLockoutUntil, isNull);
      expect(lock.evaluate(s, now).locked, isFalse);
    });

    test('reaching N triggers backoff[0] = 30s', () async {
      var s = AppSettings()..id = 0;
      const lock = PinLockout();
      for (var i = 0; i < PinLockout.kMaxAttempts; i++) {
        s = await lock.recordFailure(s, now);
      }
      expect(s.pinFailedAttempts, PinLockout.kMaxAttempts);
      expect(s.pinLockoutUntil, now.add(const Duration(seconds: 30)));
      final snap = lock.evaluate(s, now);
      expect(snap.locked, isTrue);
      expect(snap.remaining, const Duration(seconds: 30));
    });

    test('escalating backoff caps at 30m', () async {
      var s = AppSettings()..id = 0;
      const lock = PinLockout();
      final got = <int>[];
      for (var i = 1; i <= 10; i++) {
        s = await lock.recordFailure(s, now);
        if (i >= PinLockout.kMaxAttempts) {
          got.add(s.pinLockoutUntil!.difference(now).inSeconds);
        }
      }
      // attempts 5..10 -> 30s, 1m, 5m, 15m, 30m, 30m (capped)
      expect(got, [30, 60, 300, 900, 1800, 1800]);
    });

    test('after lockout expiry, evaluate unlocks', () async {
      var s = AppSettings()..id = 0;
      const lock = PinLockout();
      for (var i = 0; i < PinLockout.kMaxAttempts; i++) {
        s = await lock.recordFailure(s, now);
      }
      final later = now.add(const Duration(seconds: 31));
      expect(lock.evaluate(s, later).locked, isFalse);
      expect(lock.evaluate(s, later).remaining, Duration.zero);
    });

    test('recordSuccess resets counter and lockout', () async {
      var s = AppSettings()..id = 0;
      const lock = PinLockout();
      for (var i = 0; i < PinLockout.kMaxAttempts; i++) {
        s = await lock.recordFailure(s, now);
      }
      s = await lock.recordSuccess(s);
      expect(s.pinFailedAttempts, 0);
      expect(s.pinLockoutUntil, isNull);
      expect(lock.evaluate(s, now).locked, isFalse);
    });
  });

  group('persistence via SettingsRepository (survives process restart)', () {
    late Isar isar;

    setUpAll(() async {
      await Isar.initializeIsarCore(download: true);
      isar = await Isar.open(
        [AppSettingsSchema],
        directory: Directory.systemTemp.path,
        name: 'pin_lockout_${DateTime.now().microsecondsSinceEpoch}',
      );
    });

    setUp(() async {
      await isar.writeTxn(() => isar.appSettings.clear());
    });

    tearDownAll(() async => isar.close());

    test('lockout persists across repo re-instantiation', () async {
      final repo1 = SettingsRepository(isar);
      await repo1.update(AppSettings()..id = 0);
      var s = await repo1.get();

      final lock1 = PinLockout(repo: repo1);
      for (var i = 0; i < PinLockout.kMaxAttempts; i++) {
        s = await lock1.recordFailure(s, now);
      }

      // Simulate a process restart: brand new repo instance reads from disk.
      final repo2 = SettingsRepository(isar);
      final s2 = await repo2.get();
      expect(s2.pinFailedAttempts, PinLockout.kMaxAttempts);
      expect(s2.pinLockoutUntil, isNotNull);

      final snap = const PinLockout().evaluate(s2, now);
      expect(snap.locked, isTrue);
      expect(snap.remaining.inSeconds, 30);
    });
  });
}
