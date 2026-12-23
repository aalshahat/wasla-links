import "dart:async";

import "package:app_links/app_links.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:flutter/foundation.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:shared_preferences/shared_preferences.dart";

/// Auth failure carrying a stable key the UI translates via AppStrings.
class AuthException implements Exception {
  const AuthException(this.key);
  final String key;
  @override
  String toString() => "AuthException($key)";
}

/// Firebase Auth wrapper: email magic link + optional Google sign-in.
///
/// Every entry point is guarded: when Firebase was not initialized
/// (TODO config / init failure) [available] is false and the app simply
/// stays local-only.
class AuthService {
  static const _kPendingEmail = "wasla.pendingEmail.v1";
  static const continueUrl = "https://wasla-links.vercel.app/";
  static const androidPackage = "com.aalshahat.wasla";

  final GoogleSignIn _google = GoogleSignIn(scopes: const ["email"]);
  StreamSubscription<Uri>? _linkSub;

  bool get available {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseAuth? get _auth => available ? FirebaseAuth.instance : null;

  User? get currentUser => _auth?.currentUser;

  Stream<User?> get authState =>
      _auth?.authStateChanges() ?? const Stream<User?>.empty();

  /// Sends a passwordless sign-in link to [email] and remembers the
  /// address so the returning deep link can complete sign-in.
  Future<void> sendMagicLink(String email) async {
    final auth = _auth;
    if (auth == null) throw const AuthException("unavailable");
    final trimmed = email.trim();
    try {
      await auth.sendSignInLinkToEmail(
        email: trimmed,
        actionCodeSettings: ActionCodeSettings(
          url: continueUrl,
          handleCodeInApp: true,
          androidPackageName: androidPackage,
          androidInstallApp: true,
          androidMinimumVersion: "1",
        ),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPendingEmail, trimmed);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapCode(e.code));
    } catch (_) {
      throw const AuthException("network");
    }
  }

  /// Completes sign-in if [uri] is a Firebase email link. Returns true
  /// when sign-in happened. Needs the pending email saved earlier; on a
  /// different device the user must re-enter it (handled by caller via
  /// [pendingEmail] being null -> key "email_needed").
  Future<bool> completeEmailLink(Uri uri) async {
    final auth = _auth;
    if (auth == null) return false;
    final link = uri.toString();
    if (!auth.isSignInWithEmailLink(link)) return false;
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_kPendingEmail);
    if (email == null || email.isEmpty) {
      throw const AuthException("email_needed");
    }
    try {
      await auth.signInWithEmailLink(email: email, emailLink: link);
      await prefs.remove(_kPendingEmail);
      return true;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapCode(e.code));
    }
  }

  Future<String?> pendingEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kPendingEmail);
  }

  /// Watches incoming deep links (initial + while running) and completes
  /// magic-link sign-in. Errors go to [onError] as AuthException keys.
  Future<void> startLinkListener({
    required void Function(String errorKey) onError,
    void Function()? onEmailLinkSignedIn,
  }) async {
    if (!available) return;
    Future<void> handle(Uri? uri) async {
      if (uri == null) return;
      try {
        if (await completeEmailLink(uri)) onEmailLinkSignedIn?.call();
      } on AuthException catch (e) {
        onError(e.key);
      } catch (_) {
        onError("link_failed");
      }
    }

    if (kIsWeb) {
      await handle(Uri.base);
      return;
    }
    final appLinks = AppLinks();
    try {
      await handle(await appLinks.getInitialLink());
    } catch (_) {
      // No initial link / platform without deep links: ignore.
    }
    await _linkSub?.cancel();
    _linkSub = appLinks.uriLinkStream.listen(handle, onError: (_) {});
  }

  Future<void> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) throw const AuthException("unavailable");
    try {
      if (kIsWeb) {
        await auth.signInWithPopup(GoogleAuthProvider());
        return;
      }
      final account = await _google.signIn();
      if (account == null) throw const AuthException("cancelled");
      final tokens = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: tokens.accessToken,
        idToken: tokens.idToken,
      );
      await auth.signInWithCredential(credential);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapCode(e.code));
    } catch (_) {
      throw const AuthException("google_failed");
    }
  }

  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {}
    try {
      await _auth?.signOut();
    } catch (_) {}
  }

  void dispose() {
    _linkSub?.cancel();
  }

  String _mapCode(String code) {
    switch (code) {
      case "invalid-email":
        return "invalid_email";
      case "user-disabled":
        return "user_disabled";
      case "expired-action-code":
      case "invalid-action-code":
        return "link_expired";
      case "too-many-requests":
        return "too_many";
      case "network-request-failed":
        return "network";
      case "operation-not-allowed":
        return "not_enabled";
      case "account-exists-with-different-credential":
        return "different_credential";
      default:
        return "generic";
    }
  }
}
