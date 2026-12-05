import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/services/pin_hasher.dart';

/// In-memory pepper store so unit tests never touch the platform keystore.
/// Supports failure injection to exercise the "secure store unavailable" path.
class _FakePepperStore implements PepperStore {
  final Map<String, String> store;
  bool throwOnRead;
  bool throwOnWrite;

  _FakePepperStore({
    Map<String, String>? seed,
    this.throwOnRead = false,
    this.throwOnWrite = false,
  }) : store = {...?seed};

  @override
  Future<String?> read(String kid) async {
    if (throwOnRead) throw StateError('secure store read failed');
    return store[kid];
  }

  @override
  Future<void> write(String kid, String value) async {
    if (throwOnWrite) throw StateError('secure store write failed');
    store[kid] = value;
  }
}

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  group('PBKDF2-HMAC-SHA256 published vectors (kid=none, dkLen=32)', () {
    // Reference vectors: password="password", salt="salt".
    test('c=1', () {
      final dk = PinHasher.deriveSync(
          'password', utf8.encode('salt'), 1, 'none', null);
      expect(_hex(dk),
          '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b');
    });

    test('c=2', () {
      final dk = PinHasher.deriveSync(
          'password', utf8.encode('salt'), 2, 'none', null);
      expect(_hex(dk),
          'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43');
    });

    test('c=4096', () {
      final dk = PinHasher.deriveSync(
          'password', utf8.encode('salt'), 4096, 'none', null);
      expect(_hex(dk),
          'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a');
    });
  });

  group('hash/verify round-trip (iterations lowered for speed)', () {
    test('correct PIN verifies, wrong PIN does not', () async {
      final store = _FakePepperStore();
      final cred =
          await PinHasher.hash('1234', iterations: 1000, pepperStore: store);

      expect(PinHasher.isLegacyPin(cred), isFalse);
      expect(cred.startsWith('pbkdf2-sha256\$v1\$'), isTrue);
      expect(cred, isNot(equals('1234')));

      expect(await PinHasher.verify('1234', cred, pepperStore: store), isTrue);
      expect(await PinHasher.verify('9999', cred, pepperStore: store), isFalse);
    });

    test('salt is unique: two hashes of the same PIN differ, both verify',
        () async {
      final store = _FakePepperStore();
      final a =
          await PinHasher.hash('1234', iterations: 1000, pepperStore: store);
      final b =
          await PinHasher.hash('1234', iterations: 1000, pepperStore: store);
      expect(a, isNot(equals(b)));
      expect(await PinHasher.verify('1234', a, pepperStore: store), isTrue);
      expect(await PinHasher.verify('1234', b, pepperStore: store), isTrue);
    });
  });

  group('pepper (defense in depth)', () {
    test('correct pepper verifies', () async {
      final store = _FakePepperStore();
      final cred =
          await PinHasher.hash('1234', iterations: 1000, pepperStore: store);
      expect(cred.contains('\$k1\$'), isTrue);
      expect(await PinHasher.verify('1234', cred, pepperStore: store), isTrue);
    });

    test('different pepper -> false', () async {
      final s1 = _FakePepperStore();
      final cred =
          await PinHasher.hash('1234', iterations: 1000, pepperStore: s1);
      final s2 = _FakePepperStore(
          seed: {'k1': base64.encode(List<int>.filled(32, 7))});
      expect(await PinHasher.verify('1234', cred, pepperStore: s2), isFalse);
    });

    test('credential declares kid but pepper is missing -> false (fail closed)',
        () async {
      final store = _FakePepperStore();
      final cred =
          await PinHasher.hash('1234', iterations: 1000, pepperStore: store);
      expect(cred.contains('\$k1\$'), isTrue);
      final empty = _FakePepperStore();
      expect(await PinHasher.verify('1234', cred, pepperStore: empty), isFalse);
    });

    test(
        'secure store unavailable -> kid=none, still verifies (never clear PIN)',
        () async {
      final throwing = _FakePepperStore(throwOnRead: true, throwOnWrite: true);
      final cred =
          await PinHasher.hash('1234', iterations: 1000, pepperStore: throwing);
      expect(cred.contains('\$none\$'), isTrue);
      // kid=none means verification needs no pepper and must still succeed.
      expect(
          await PinHasher.verify('1234', cred, pepperStore: throwing), isTrue);
    });
  });

  group('parse / isLegacyPin / constantTimeEquals', () {
    test('parse extracts algorithm, version, iter, salt, dk, kid, len',
        () async {
      final store = _FakePepperStore();
      final cred =
          await PinHasher.hash('123456', iterations: 1234, pepperStore: store);
      final p = PinHasher.parse(cred);
      expect(p.alg, 'pbkdf2-sha256');
      expect(p.version, 'v1');
      expect(p.iterations, 1234);
      expect(p.length, 6);
      expect(p.kid, 'k1');
      expect(p.salt.length, 16);
      expect(p.dk.length, 32);
    });

    test('parse rejects malformed credentials', () {
      expect(() => PinHasher.parse('not-a-credential'), throwsFormatException);
      expect(() => PinHasher.parse('argon2id\$v1\$1\$a\$b\$k1\$4'),
          throwsFormatException);
    });

    test('isLegacyPin matches 4-6 digit clear PINs only', () async {
      expect(PinHasher.isLegacyPin('1234'), isTrue);
      expect(PinHasher.isLegacyPin('123456'), isTrue);
      expect(PinHasher.isLegacyPin('123'), isFalse);
      expect(PinHasher.isLegacyPin('1234567'), isFalse);
      expect(PinHasher.isLegacyPin('abcd'), isFalse);
      final cred = await PinHasher.hash('1234',
          iterations: 100, pepperStore: _FakePepperStore());
      expect(PinHasher.isLegacyPin(cred), isFalse);
    });

    test('constantTimeEquals handles equal, unequal and length mismatch', () {
      expect(PinHasher.constantTimeEquals([1, 2, 3], [1, 2, 3]), isTrue);
      expect(PinHasher.constantTimeEquals([1, 2, 3], [1, 2, 4]), isFalse);
      expect(PinHasher.constantTimeEquals([1, 2], [1, 2, 3]), isFalse);
      expect(PinHasher.constantTimeEquals(<int>[], <int>[]), isTrue);
    });
  });
}
