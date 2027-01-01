import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Parsed representation of a stored PIN credential (v2).
///
/// Encodes enough to verify a PIN without ever touching the clear PIN:
/// algorithm, format version, iterations, salt, derived key, pepper id and the
/// PIN length (used by the lock UI for dots / auto-submit). See ADR-011 / plan
/// §3-D1.
class PinCredential {
  final String alg;
  final String version;
  final int iterations;
  final List<int> salt;
  final List<int> dk;
  final String kid;
  final int length;

  const PinCredential({
    required this.alg,
    required this.version,
    required this.iterations,
    required this.salt,
    required this.dk,
    required this.kid,
    required this.length,
  });

  bool get hasPepper => kid != 'none';
}

/// Abstraction over the OS secure store that holds the pepper, so tests can
/// inject an in-memory fake without touching the platform keystore.
abstract class PepperStore {
  Future<String?> read(String kid);
  Future<void> write(String kid, String value);
}

/// Production pepper store backed by `flutter_secure_storage`
/// (Android Keystore / EncryptedSharedPreferences). The pepper never lives in
/// Isar nor in the backup — only here, keyed by `kid` (ADR-011 §D2).
class SecurePepperStore implements PepperStore {
  // v10 migrates data encrypted with the pre-v10 Android ciphers; enable the
  // algorithm-change + backup migration so the existing pepper stays readable
  // (direct 9->11 would drop old algorithms and lose the pepper). See spec 062.
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      migrateOnAlgorithmChange: true,
      migrateWithBackup: true,
    ),
  );
  static const String _prefix = 'noova.pin.pepper.';

  const SecurePepperStore();

  @override
  Future<String?> read(String kid) async {
    try {
      return await _storage.read(key: '$_prefix$kid');
    } catch (_) {
      // Store unavailable → treat as absent; callers degrade to kid=none on
      // creation and fail closed on verify (never clear PIN).
      return null;
    }
  }

  @override
  Future<void> write(String kid, String value) async {
    await _storage.write(key: '$_prefix$kid', value: value);
  }
}

/// Hardened PIN hashing: PBKDF2-HMAC-SHA256 + per-credential salt + an optional
/// pepper held in the OS keystore. Stored format (never the PIN):
///
/// ```
/// pbkdf2-sha256$v1$<iter>$<saltB64>$<dkB64>$<kid>$<len>
/// ```
///
/// The KDF runs off the UI isolate (`Isolate.run`); `verify` is async. See
/// ADR-011 and `specs/011-pin-security-harden/plan.md` §3.
class PinHasher {
  PinHasher._();

  static const String algorithm = 'pbkdf2-sha256';
  static const String formatVersion = 'v1';
  static const int saltBytes = 16;
  static const int dkLen = 32;
  static const int pepperBytes = 32;
  static const String pepperKid = 'k1';

  /// Target iteration count (OWASP 2023 base for PBKDF2-HMAC-SHA256). The value
  /// actually used is persisted in each credential (`<iter>`), so raising it
  /// later does not invalidate old hashes. Mutable so tests can lower it to
  /// keep the suite fast; production keeps the hardened default.
  static int targetIterations = 210000;

  static final Random _secureRandom = Random.secure();

  /// Cryptographically secure random bytes (salt / pepper).
  static List<int> randomBytes(int n) {
    final bytes = List<int>.filled(n, 0);
    for (var i = 0; i < n; i++) {
      bytes[i] = _secureRandom.nextInt(256);
    }
    return bytes;
  }

  /// Derives a v2 credential string for [pin]. Never stores the clear PIN.
  ///
  /// [iterations] defaults to [targetIterations]; [pepperStore] defaults to the
  /// OS secure store. If the store is unavailable the credential degrades to
  /// `kid=none` (PBKDF2 only) — never to a clear PIN.
  static Future<String> hash(
    String pin, {
    int? iterations,
    PepperStore? pepperStore,
  }) async {
    final iter = iterations ?? targetIterations;
    final salt = randomBytes(saltBytes);
    final store = pepperStore ?? const SecurePepperStore();

    List<int>? pepper;
    var kid = 'none';
    try {
      final existing = await store.read(pepperKid);
      if (existing != null) {
        final decoded = base64.decode(existing);
        if (decoded.length == pepperBytes) {
          pepper = decoded;
          kid = pepperKid;
        }
      }
      if (pepper == null) {
        final p = randomBytes(pepperBytes);
        await store.write(pepperKid, base64.encode(p));
        pepper = p;
        kid = pepperKid;
      }
    } catch (_) {
      // Secure store unavailable → degrade to kid=none (pepper-less).
      pepper = null;
      kid = 'none';
    }

    final dk = await _deriveOffIsolate(pin, salt, iter, kid, pepper);
    return <String>[
      algorithm,
      formatVersion,
      '$iter',
      base64.encode(salt),
      base64.encode(dk),
      kid,
      '${pin.length}',
    ].join(r'$');
  }

  /// Verifies [pin] against a stored credential in constant time. Returns
  /// `false` (fails closed) for malformed credentials or when the credential
  /// declares a pepper that is missing/unreadable.
  static Future<bool> verify(
    String pin,
    String stored, {
    PepperStore? pepperStore,
  }) async {
    final PinCredential p;
    try {
      p = parse(stored);
    } catch (_) {
      return false; // unknown format → fail closed (require re-setup)
    }

    List<int>? pepper;
    if (p.kid != 'none') {
      final store = pepperStore ?? const SecurePepperStore();
      try {
        final existing = await store.read(p.kid);
        if (existing == null) return false; // fail closed: pepper missing
        pepper = base64.decode(existing);
      } catch (_) {
        return false;
      }
      if (pepper.length != pepperBytes) return false;
    }

    final dk = await _deriveOffIsolate(
      pin,
      p.salt,
      p.iterations,
      p.kid,
      pepper,
    );
    return constantTimeEquals(dk, p.dk);
  }

  static Future<List<int>> _deriveOffIsolate(
    String pin,
    List<int> salt,
    int iterations,
    String kid,
    List<int>? pepper,
  ) {
    // Runs the (≥250ms) KDF off the UI isolate.
    return Isolate.run(() => deriveSync(pin, salt, iterations, kid, pepper));
  }

  /// Pure, synchronous derivation (exposed for vector tests and reuse).
  /// When [kid] != 'none' applies HMAC-SHA256(pepper, PBKDF2) as the pepper.
  static List<int> deriveSync(
    String pin,
    List<int> salt,
    int iterations,
    String kid,
    List<int>? pepper,
  ) {
    final dk0 = _pbkdf2(utf8.encode(pin), salt, iterations, dkLen);
    if (kid == 'none') return dk0;
    return Hmac(sha256, pepper!).convert(dk0).bytes;
  }

  /// Standard PBKDF2 over HMAC-SHA256 (RFC 8018).
  static List<int> _pbkdf2(
    List<int> password,
    List<int> salt,
    int iterations,
    int keyLen,
  ) {
    const hLen = 32; // SHA-256 output length
    final hmac = Hmac(sha256, password);
    final blockCount = (keyLen + hLen - 1) ~/ hLen;
    final out = <int>[];
    for (var block = 1; block <= blockCount; block++) {
      final first = <int>[
        ...salt,
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ];
      var u = hmac.convert(first).bytes;
      final acc = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < hLen; j++) {
          acc[j] ^= u[j];
        }
      }
      out.addAll(acc);
    }
    return out.sublist(0, keyLen);
  }

  /// Parses a v2 credential. Throws [FormatException] on anything unexpected.
  static PinCredential parse(String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 7) {
      throw const FormatException('Credencial de PIN inválida');
    }
    if (parts[0] != algorithm) {
      throw const FormatException('Algoritmo de PIN no soportado');
    }
    final iter = int.tryParse(parts[2]);
    if (iter == null || iter <= 0) {
      throw const FormatException('Iteraciones de PIN inválidas');
    }
    final List<int> salt;
    final List<int> dk;
    try {
      salt = base64.decode(parts[3]);
      dk = base64.decode(parts[4]);
    } catch (_) {
      throw const FormatException('Credencial de PIN corrupta');
    }
    final len = int.tryParse(parts[6]);
    if (len == null || len < 1) {
      throw const FormatException('Longitud de PIN inválida');
    }
    return PinCredential(
      alg: parts[0],
      version: parts[1],
      iterations: iter,
      salt: salt,
      dk: dk,
      kid: parts[5],
      length: len,
    );
  }

  /// Legacy = a stored 4–6 digit clear PIN (pre-011), not a v2 credential.
  static bool isLegacyPin(String stored) =>
      !stored.startsWith(r'pbkdf2-sha256$') &&
      RegExp(r'^\d{4,6}$').hasMatch(stored);

  /// Constant-time comparison: no early exit, length-independent loop bound.
  static bool constantTimeEquals(List<int> a, List<int> b) {
    final len = a.length >= b.length ? a.length : b.length;
    var diff = a.length ^ b.length;
    for (var i = 0; i < len; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      diff |= x ^ y;
    }
    return diff == 0;
  }
}
