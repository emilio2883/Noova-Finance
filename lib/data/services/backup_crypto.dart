import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Password-based envelope encryption for `.noova` backups.
///
/// Format: `NOOVABAK1:<base64(json payload)>` where the payload holds the
/// PBKDF2 salt, AES-GCM nonce, ciphertext and MAC. Legacy plaintext JSON
/// backups (no magic prefix) are still readable via [isEncrypted] == false.
class BackupCrypto {
  static const String magic = 'NOOVABAK1';
  static const int iterations = 100000;

  static bool isEncrypted(String content) => content.startsWith('$magic:');

  static Future<String> encrypt(String plaintext, String password) async {
    final salt = _randomBytes(16);
    final key = await _deriveKey(password, salt, iterations);
    final algo = AesGcm.with256bits();
    final nonce = algo.newNonce();
    final box = await algo.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
      nonce: nonce,
    );
    final payload = <String, dynamic>{
      'v': 1,
      'kdf': 'pbkdf2-sha256',
      'iter': iterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(box.nonce),
      'ct': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    };
    return '$magic:${base64Encode(utf8.encode(jsonEncode(payload)))}';
  }

  static Future<String> decrypt(String envelope, String password) async {
    if (!isEncrypted(envelope)) {
      throw const FormatException('No es un respaldo cifrado');
    }
    final encoded = envelope.substring(magic.length + 1);
    final payload =
        jsonDecode(utf8.decode(base64Decode(encoded))) as Map<String, dynamic>;
    final salt = base64Decode(payload['salt'] as String);
    final iter = payload['iter'] as int? ?? iterations;
    final key = await _deriveKey(password, salt, iter);
    final algo = AesGcm.with256bits();
    final box = SecretBox(
      base64Decode(payload['ct'] as String),
      nonce: base64Decode(payload['nonce'] as String),
      mac: Mac(base64Decode(payload['mac'] as String)),
    );
    final clear = await algo.decrypt(box, secretKey: key);
    return utf8.decode(clear);
  }

  static Future<SecretKey> _deriveKey(
    String password,
    List<int> salt,
    int iter,
  ) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iter,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
  }

  static List<int> _randomBytes(int n) {
    final r = Random.secure();
    return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
  }
}
