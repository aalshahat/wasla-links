import "dart:typed_data";

import "package:flutter_test/flutter_test.dart";
import "package:wasla_links/services/key_crypto.dart";

void main() {
  test("decrypts the web test vector (cross-platform format)", () {
    // uid "test-uid", iv bytes 00..0b, plaintext "test-provider-key",
    // produced by WebCrypto/Node AES-256-GCM.
    const value =
        "enc:v1:AAECAwQFBgcICQoL:fSzzm78byZNzIj/h4hY/bcj5e39kiY2OpBHIQcppeWsZ";
    expect(
      KeyCrypto.tryDecryptValue(value, KeyCrypto.uidKeyBytes("test-uid")),
      "test-provider-key",
    );
  });

  test("round-trips and rejects the wrong uid", () {
    final key = KeyCrypto.uidKeyBytes("uid-abc");
    final value = KeyCrypto.encryptValue("sk-live-123", key);
    expect(value, startsWith("enc:v1:"));
    expect(KeyCrypto.tryDecryptValue(value, key), "sk-live-123");
    expect(
      KeyCrypto.tryDecryptValue(value, KeyCrypto.uidKeyBytes("other")),
      isNull,
    );
  });

  test("legacy plaintext passes through decryptMap", () {
    final out = KeyCrypto.decryptMap(
        {"cuttly": "plain-old-key"}, Uint8List(32));
    expect(out["cuttly"], "plain-old-key");
  });
}
