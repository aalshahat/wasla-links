import "dart:convert";
import "dart:math";
import "dart:typed_data";

import "package:crypto/crypto.dart" as crypto;
import "package:encrypt/encrypt.dart" as enc;

/// Provider-key encryption at rest — byte-identical to the web app.
///
/// Format (identical web + Flutter, do not change without a v2):
///   "enc:v1:<base64 iv>:<base64 ciphertext+tag>"
/// AES-256-GCM, IV = 12 random bytes, tag = 128-bit appended.
/// Signed-in key  = SHA-256(UTF-8 "wasla-links:v1:" + uid).
/// Signed-out key = random 32-byte device key kept in
/// shared_preferences next to the ciphertext (obfuscation-grade only).
/// Legacy plaintext values (no prefix) pass through and are
/// re-encrypted on the next persist/sync.
///
/// Test vector: uid "test-uid", iv bytes 00..0b,
/// plaintext "test-provider-key" ->
/// enc:v1:AAECAwQFBgcICQoL:fSzzm78byZNzIj/h4hY/bcj5e39kiY2OpBHIQcppeWsZ
class KeyCrypto {
  static const prefix = "enc:v1:";

  static bool isEncrypted(String? value) =>
      value != null && value.startsWith(prefix);

  /// AES-256 key bytes derived from the signed-in user's uid.
  static Uint8List uidKeyBytes(String uid) => Uint8List.fromList(
      crypto.sha256.convert(utf8.encode("wasla-links:v1:$uid")).bytes);

  /// Fresh random 32-byte device key (signed-out local storage).
  static Uint8List newDeviceKeyBytes() {
    final random = Random.secure();
    return Uint8List.fromList(
        List<int>.generate(32, (_) => random.nextInt(256)));
  }

  static String encryptValue(String plain, Uint8List keyBytes) {
    final iv = enc.IV.fromSecureRandom(12);
    final encrypter =
        enc.Encrypter(enc.AES(enc.Key(keyBytes), mode: enc.AESMode.gcm));
    final encrypted = encrypter.encryptBytes(utf8.encode(plain), iv: iv);
    return "$prefix${iv.base64}:${encrypted.base64}";
  }

  /// Returns null when [value] is malformed or does not decrypt with
  /// [keyBytes] (wrong context / tampered). Callers treat null as
  /// "no key" rather than crashing.
  static String? tryDecryptValue(String value, Uint8List keyBytes) {
    final parts = value.split(":");
    if (parts.length != 4 || parts[0] != "enc" || parts[1] != "v1") {
      return null;
    }
    try {
      final iv = enc.IV.fromBase64(parts[2]);
      final cipherBytes = base64Decode(parts[3]);
      final encrypter =
          enc.Encrypter(enc.AES(enc.Key(keyBytes), mode: enc.AESMode.gcm));
      final plainBytes =
          encrypter.decryptBytes(enc.Encrypted(cipherBytes), iv: iv);
      return utf8.decode(plainBytes);
    } catch (_) {
      return null;
    }
  }

  /// Encrypts every non-empty value; already-encrypted values pass
  /// through unchanged (never double-encrypt).
  static Map<String, String> encryptMap(
      Map<String, String> plain, Uint8List keyBytes) {
    return {
      for (final entry in plain.entries)
        if (entry.value.isNotEmpty)
          entry.key: isEncrypted(entry.value)
              ? entry.value
              : encryptValue(entry.value, keyBytes),
    };
  }

  /// Decrypts a stored/synced map. Legacy plaintext passes through;
  /// values that fail to decrypt are dropped (treated as missing).
  static Map<String, String> decryptMap(
      Map<String, String> stored, Uint8List keyBytes) {
    final out = <String, String>{};
    for (final entry in stored.entries) {
      if (entry.value.isEmpty) continue;
      if (!isEncrypted(entry.value)) {
        out[entry.key] = entry.value; // legacy plaintext
        continue;
      }
      final plain = tryDecryptValue(entry.value, keyBytes);
      if (plain != null && plain.isNotEmpty) out[entry.key] = plain;
    }
    return out;
  }
}
