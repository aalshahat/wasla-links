// Firebase config for project wasla-links (public client config).
import "package:firebase_core/firebase_core.dart" show FirebaseOptions;
import "package:flutter/foundation.dart"
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          "DefaultFirebaseOptions are not configured for this platform.",
        );
    }
  }

  /// True when real config is present; main() initializes Firebase then.
  static bool get isConfigured =>
      !web.apiKey.startsWith("TODO") && !android.apiKey.startsWith("TODO");

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyBMShG9VZUdg9f__hD_lUs1SC-P6hVkJgk",
    appId: "1:518737509089:web:87a37de476b7da155c55a0",
    messagingSenderId: "518737509089",
    projectId: "wasla-links",
    authDomain: "wasla-links.firebaseapp.com",
    storageBucket: "wasla-links.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyDt7ixuJQt7kczAHTmAN6O7_H3WKV0xHsM",
    appId: "1:518737509089:android:fb99e52e65a0434d5c55a0",
    messagingSenderId: "518737509089",
    projectId: "wasla-links",
    storageBucket: "wasla-links.firebasestorage.app",
  );
}
