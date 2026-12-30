import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/services/backup_crypto.dart';

void main() {
  test('encrypt/decrypt roundtrip', () async {
    const plain = '{"schemaVersion":2,"transactions":[]}';
    final env = await BackupCrypto.encrypt(plain, 'clave1234');
    expect(BackupCrypto.isEncrypted(env), isTrue);
    expect(env.startsWith('NOOVABAK1:'), isTrue);
    expect(env.contains(plain), isFalse); // ciphertext, not plaintext
    final out = await BackupCrypto.decrypt(env, 'clave1234');
    expect(out, plain);
  });

  test('wrong password fails', () async {
    final env = await BackupCrypto.encrypt('secret-data', 'correct1');
    await expectLater(BackupCrypto.decrypt(env, 'wrong1'), throwsA(anything));
  });

  test('plaintext is not treated as encrypted', () {
    expect(BackupCrypto.isEncrypted('{"schemaVersion":2}'), isFalse);
  });
}
