import "dart:async";
import "dart:convert";
import "dart:typed_data";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../models/short_link.dart";
import "auth_service.dart";
import "key_crypto.dart";

enum SyncStatus { localOnly, syncing, synced, error, unavailable }

enum AuthNoticeKind { signedIn, syncError, syncRestored, authError }

/// One-shot sign-in/sync event for the UI to surface as a floating
/// toast (consumed by RootShell, wherever the user currently is).
class AuthNotice {
  const AuthNotice(this.kind, {this.who, this.errorKey});
  final AuthNoticeKind kind;
  final String? who;
  final String? errorKey;
}

/// Central app state.
///
/// Signed out (or Firebase not configured): everything lives on this
/// device only (shared_preferences), exactly as before.
/// Signed in: links, provider keys/domains, default provider and
/// language sync to Firestore under users/{uid} (+ links subcollection),
/// so reinstalling / switching device and signing in restores all data.
class AppState extends ChangeNotifier {
  static const _kLinks = "wasla.links.v1";
  static const _kKeys = "wasla.providerKeys.v1";
  static const _kDomains = "wasla.providerDomains.v1";
  static const _kDefault = "wasla.defaultProvider.v1";
  static const _kLang = "wasla_lang";
  static const _kDeviceKey = "wasla.deviceKey.v1";

  final AuthService auth = AuthService();

  List<ShortLink> links = const [];

  /// Provider keys, plaintext in memory only. At rest (shared
  /// preferences + Firestore) they are AES-256-GCM encrypted via
  /// KeyCrypto: uid-derived key signed in, device key signed out.
  Map<String, String> _keys = {};

  /// Encrypted values we cannot decrypt yet (e.g. uid-encrypted
  /// while signed out). Preserved untouched on persist; read as
  /// "no key" until sign-in makes them decryptable.
  Map<String, String> _pendingCipher = {};
  Uint8List? _deviceKeyBytes;
  Map<String, String> _domains = {};
  String defaultProvider = "cuttly";
  String language = "en"; // "ar" | "en"
  bool ready = false;

  // --- account / sync state (for UI) ---
  String? userEmail;
  String? userName;
  String? userPhotoUrl;
  SyncStatus syncStatus = SyncStatus.localOnly;
  DateTime? lastSyncAt;
  String? authErrorKey;
  AuthNotice? pendingAuthNotice;
  bool _authSeen = false;
  bool _wasSignedIn = false;
  bool _emailLinkJustSignedIn = false;

  /// Returns and clears the pending toast notice, if any.
  AuthNotice? consumeAuthNotice() {
    final notice = pendingAuthNotice;
    pendingAuthNotice = null;
    if (notice?.kind == AuthNoticeKind.authError) authErrorKey = null;
    return notice;
  }

  void _setSyncStatus(SyncStatus next) {
    if (next == syncStatus) return;
    final prev = syncStatus;
    syncStatus = next;
    if (next == SyncStatus.error && signedIn) {
      pendingAuthNotice = const AuthNotice(AuthNoticeKind.syncError);
    } else if (prev == SyncStatus.error && next == SyncStatus.synced) {
      pendingAuthNotice = const AuthNotice(AuthNoticeKind.syncRestored);
    }
  }

  bool get signedIn => userEmail != null;
  bool get firebaseAvailable => auth.available;

  String? _uid;
  bool _merging = false;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _linksSub;

  FirebaseFirestore? get _db =>
      auth.available ? FirebaseFirestore.instance : null;

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return null;
    return db.collection("users").doc(uid);
  }

  CollectionReference<Map<String, dynamic>>? get _linksCol =>
      _userDoc?.collection("links");

  Future<Uint8List> _deviceKey() async {
    final cached = _deviceKeyBytes;
    if (cached != null) return cached;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_kDeviceKey);
    if (stored != null) {
      try {
        final bytes = base64Decode(stored);
        if (bytes.length == 32) {
          return _deviceKeyBytes = Uint8List.fromList(bytes);
        }
      } catch (_) {}
    }
    final fresh = KeyCrypto.newDeviceKeyBytes();
    await prefs.setString(_kDeviceKey, base64Encode(fresh));
    return _deviceKeyBytes = fresh;
  }

  /// Key bytes for the current context: uid-derived when signed in,
  /// device key when signed out.
  Future<Uint8List> _currentKeyBytes() async {
    final uid = _uid;
    return uid != null ? KeyCrypto.uidKeyBytes(uid) : await _deviceKey();
  }

  Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    final rawLinks = prefs.getString(_kLinks);
    if (rawLinks != null) {
      try {
        links = (jsonDecode(rawLinks) as List)
            .map((e) => ShortLink.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        links = const [];
      }
    }
    final storedKeys = _decodeMap(prefs.getString(_kKeys));
    final deviceKey = await _deviceKey();
    var sawLegacyPlaintext = false;
    for (final entry in storedKeys.entries) {
      if (entry.value.isEmpty) continue;
      if (!KeyCrypto.isEncrypted(entry.value)) {
        _keys[entry.key] = entry.value; // legacy plaintext
        sawLegacyPlaintext = true;
        continue;
      }
      final plain = KeyCrypto.tryDecryptValue(entry.value, deviceKey);
      if (plain != null && plain.isNotEmpty) {
        _keys[entry.key] = plain;
      } else {
        _pendingCipher[entry.key] = entry.value;
      }
    }
    _domains = _decodeMap(prefs.getString(_kDomains));
    defaultProvider = prefs.getString(_kDefault) ?? "cuttly";
    language = prefs.getString(_kLang) == "ar" ? "ar" : "en";
    ready = true;
    if (sawLegacyPlaintext) await _persist();
    if (!auth.available) _setSyncStatus(SyncStatus.unavailable);
    notifyListeners();

    if (auth.available) {
      _authSub = auth.authState.listen(_onAuthChanged);
      unawaited(auth.startLinkListener(
        onError: (key) {
          authErrorKey = key;
          pendingAuthNotice =
              AuthNotice(AuthNoticeKind.authError, errorKey: key);
          notifyListeners();
        },
        onEmailLinkSignedIn: () {
          _emailLinkJustSignedIn = true;
          // If auth state already settled signed-in, toast now;
          // otherwise _onAuthChanged toasts on the user emission.
          if (_authSeen && signedIn) {
            pendingAuthNotice = AuthNotice(AuthNoticeKind.signedIn,
                who: userName?.isNotEmpty == true ? userName : userEmail);
            notifyListeners();
          }
        },
      ));
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    _linksSub?.cancel();
    auth.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- auth

  Future<void> sendMagicLink(String email) => auth.sendMagicLink(email);

  Future<void> signInWithGoogle() => auth.signInWithGoogle();

  Future<void> signOut() async {
    await auth.signOut();
    // _onAuthChanged(null) tears down listeners; local data stays.
  }

  void clearAuthError() {
    authErrorKey = null;
    notifyListeners();
  }

  Future<void> _onAuthChanged(User? user) async {
    await _profileSub?.cancel();
    await _linksSub?.cancel();
    _profileSub = null;
    _linksSub = null;

    if (user == null) {
      _authSeen = true;
      _wasSignedIn = false;
      _uid = null;
      userEmail = null;
      userName = null;
      userPhotoUrl = null;
      // Re-encrypt local keys under the device key so they stay
      // usable signed out; pending uid ciphertext is preserved.
      unawaited(_persist());
      _setSyncStatus(
          auth.available ? SyncStatus.localOnly : SyncStatus.unavailable);
      notifyListeners();
      return;
    }

    _uid = user.uid;
    userEmail = user.email;
    userName = user.displayName;
    userPhotoUrl = user.photoURL;
    authErrorKey = null;
    // Welcome toast on a fresh sign-in (Google / magic link / deep
    // link), not when a saved session is restored on app launch.
    final freshSignIn =
        _emailLinkJustSignedIn || (_authSeen && !_wasSignedIn);
    _emailLinkJustSignedIn = false;
    _authSeen = true;
    _wasSignedIn = true;
    if (freshSignIn) {
      pendingAuthNotice = AuthNotice(AuthNoticeKind.signedIn,
          who: user.displayName?.isNotEmpty == true
              ? user.displayName
              : user.email);
    }
    notifyListeners();

    // Values stored uid-encrypted (e.g. synced earlier, then signed
    // out on another context) become readable now.
    final uidKey = KeyCrypto.uidKeyBytes(user.uid);
    for (final entry in _pendingCipher.entries.toList()) {
      final plain = KeyCrypto.tryDecryptValue(entry.value, uidKey);
      if (plain != null && plain.isNotEmpty) {
        _keys.putIfAbsent(entry.key, () => plain);
        _pendingCipher.remove(entry.key);
      }
    }

    await _mergeWithCloud(user);
    _listenToCloud();
  }

  // ------------------------------------------------------------ sync core

  /// First sign-in merge: union of local + cloud.
  /// Links union by shortUrl (newest createdAt wins, clicks = max);
  /// cloud keys/domains win per provider, local-only ones upload.
  Future<void> _mergeWithCloud(User user) async {
    final userDoc = _userDoc;
    final linksCol = _linksCol;
    if (userDoc == null || linksCol == null) return;
    _merging = true;
    _setSyncStatus(SyncStatus.syncing);
    notifyListeners();
    try {
      final profileSnap = await userDoc.get();
      final cloud = profileSnap.data() ?? const <String, dynamic>{};
      final cloudKeys = KeyCrypto.decryptMap(
          _stringMap(cloud["keys"]), KeyCrypto.uidKeyBytes(user.uid));
      final cloudDomains = _stringMap(cloud["domains"]);

      _keys = {..._keys, ...cloudKeys};
      _domains = {..._domains, ...cloudDomains};
      final cloudProvider = cloud["provider"] as String?;
      if (cloudProvider != null && cloudProvider.isNotEmpty) {
        defaultProvider = cloudProvider;
      }
      final cloudLang = cloud["language"] as String?;
      if (cloudLang == "ar" || cloudLang == "en") language = cloudLang!;

      final linksSnap = await linksCol.get();
      final byUrl = <String, ShortLink>{};
      void offer(ShortLink link) {
        final existing = byUrl[link.shortUrl];
        if (existing == null ||
            link.createdAt.isAfter(existing.createdAt)) {
          byUrl[link.shortUrl] = link.copyWith(
            clicks: link.clicks > (existing?.clicks ?? 0)
                ? link.clicks
                : (existing?.clicks ?? link.clicks),
          );
        } else if (link.clicks > existing.clicks) {
          byUrl[link.shortUrl] = existing.copyWith(clicks: link.clicks);
        }
      }

      for (final link in links) {
        offer(link);
      }
      for (final doc in linksSnap.docs) {
        try {
          offer(ShortLink.fromJson(doc.data()));
        } catch (_) {
          // Skip malformed cloud docs rather than failing the merge.
        }
      }
      links = byUrl.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      await _persist();
      await _pushProfile(user);
      final batch = _db!.batch();
      for (final link in links) {
        batch.set(linksCol.doc(_linkDocId(link)), link.toJson());
      }
      await batch.commit();

      _setSyncStatus(SyncStatus.synced);
      lastSyncAt = DateTime.now();
    } catch (_) {
      _setSyncStatus(SyncStatus.error);
    } finally {
      _merging = false;
      notifyListeners();
    }
  }

  void _listenToCloud() {
    final userDoc = _userDoc;
    final linksCol = _linksCol;
    if (userDoc == null || linksCol == null) return;

    _profileSub = userDoc.snapshots().listen((snap) async {
      if (_merging) return;
      final data = snap.data();
      if (data == null) return;
      final uid = _uid;
      if (uid == null) return;
      final keys = KeyCrypto.decryptMap(
          _stringMap(data["keys"]), KeyCrypto.uidKeyBytes(uid));
      final domains = _stringMap(data["domains"]);
      final provider = data["provider"] as String?;
      final lang = data["language"] as String?;
      var changed = false;
      if (!mapEquals(keys, _keys)) {
        _keys = keys;
        changed = true;
      }
      if (!mapEquals(domains, _domains)) {
        _domains = domains;
        changed = true;
      }
      if (provider != null && provider.isNotEmpty &&
          provider != defaultProvider) {
        defaultProvider = provider;
        changed = true;
      }
      if ((lang == "ar" || lang == "en") && lang != language) {
        language = lang!;
        changed = true;
      }
      if (changed) {
        await _persist();
        lastSyncAt = DateTime.now();
        notifyListeners();
      }
    }, onError: (_) => _markSyncError());

    _linksSub = linksCol.snapshots().listen((snap) async {
      if (_merging) return;
      final remote = <ShortLink>[];
      for (final doc in snap.docs) {
        try {
          remote.add(ShortLink.fromJson(doc.data()));
        } catch (_) {}
      }
      remote.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final same = remote.length == links.length &&
          remote.every((r) => links.any(
              (l) => l.shortUrl == r.shortUrl && l.clicks == r.clicks));
      if (!same) {
        links = remote;
        await _persist();
        lastSyncAt = DateTime.now();
        notifyListeners();
      }
    }, onError: (_) => _markSyncError());
  }

  void _markSyncError() {
    if (signedIn) {
      _setSyncStatus(SyncStatus.error);
      notifyListeners();
    }
  }

  String _linkDocId(ShortLink link) =>
      base64Url.encode(utf8.encode(link.shortUrl)).replaceAll("=", "");

  Map<String, String> _stringMap(Object? raw) {
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()))
        ..removeWhere((_, v) => v.isEmpty);
    }
    return {};
  }

  Future<void> _pushProfile([User? user]) async {
    final userDoc = _userDoc;
    final uid = _uid;
    if (userDoc == null || uid == null) return;
    try {
      await userDoc.set({
        "email": user?.email ?? userEmail,
        "provider": defaultProvider,
        "language": language,
        "keys": KeyCrypto.encryptMap(_keys, KeyCrypto.uidKeyBytes(uid)),
        "domains": Map<String, String>.from(_domains)
          ..removeWhere((_, v) => v.isEmpty),
        "updatedAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (syncStatus != SyncStatus.syncing) {
        _setSyncStatus(SyncStatus.synced);
        lastSyncAt = DateTime.now();
      }
    } catch (_) {
      _markSyncError();
    }
  }

  Future<void> _pushLink(ShortLink link) async {
    final linksCol = _linksCol;
    if (linksCol == null) return;
    try {
      await linksCol.doc(_linkDocId(link)).set(link.toJson());
      _setSyncStatus(SyncStatus.synced);
      lastSyncAt = DateTime.now();
    } catch (_) {
      _markSyncError();
    }
  }

  Future<void> _deleteCloudLink(ShortLink link) async {
    final linksCol = _linksCol;
    if (linksCol == null) return;
    try {
      await linksCol.doc(_linkDocId(link)).delete();
    } catch (_) {
      _markSyncError();
    }
  }

  // ------------------------------------------------------------- local io

  Map<String, String> _decodeMap(String? raw) {
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kLinks, jsonEncode(links.map((l) => l.toJson()).toList()));
    final encryptedKeys =
        KeyCrypto.encryptMap(_keys, await _currentKeyBytes());
    for (final entry in _pendingCipher.entries) {
      encryptedKeys.putIfAbsent(entry.key, () => entry.value);
    }
    await prefs.setString(_kKeys, jsonEncode(encryptedKeys));
    await prefs.setString(_kDomains, jsonEncode(_domains));
    await prefs.setString(_kDefault, defaultProvider);
    await prefs.setString(_kLang, language);
  }

  String? keyFor(String providerId) {
    final key = _keys[providerId];
    return (key == null || key.isEmpty) ? null : key;
  }

  String? domainFor(String providerId) {
    final domain = _domains[providerId];
    return (domain == null || domain.isEmpty) ? null : domain;
  }

  // ------------------------------------------------------------ mutations
  // Every mutation persists locally and writes through to Firestore
  // when signed in.

  Future<ShortLink> addLink(ShortLink link) async {
    final saved = link.copyWith(
        id: DateTime.now().microsecondsSinceEpoch.toString());
    links = [saved, ...links];
    notifyListeners();
    await _persist();
    await _pushLink(saved);
    return saved;
  }

  Future<void> deleteLink(String linkId) async {
    ShortLink? removed;
    for (final l in links) {
      if (l.id == linkId) removed = l;
    }
    links = links.where((l) => l.id != linkId).toList();
    notifyListeners();
    await _persist();
    if (removed != null) await _deleteCloudLink(removed);
  }

  Future<void> updateClicks(String linkId, int clicks) async {
    ShortLink? updated;
    links = [
      for (final l in links)
        if (l.id == linkId) (updated = l.copyWith(clicks: clicks)) else l
    ];
    notifyListeners();
    await _persist();
    if (updated != null) await _pushLink(updated!);
  }

  Future<void> saveProviderKey(String providerId, String key) async {
    _keys[providerId] = key.trim();
    _pendingCipher.remove(providerId);
    notifyListeners();
    await _persist();
    await _pushProfile();
  }

  Future<void> deleteProviderKey(String providerId) async {
    _keys.remove(providerId);
    _pendingCipher.remove(providerId);
    notifyListeners();
    await _persist();
    await _pushProfile();
  }

  Future<void> saveProviderDomain(String providerId, String domain) async {
    _domains[providerId] = domain.trim();
    notifyListeners();
    await _persist();
    await _pushProfile();
  }

  Future<void> setDefaultProvider(String providerId) async {
    defaultProvider = providerId;
    notifyListeners();
    await _persist();
    await _pushProfile();
  }

  Future<void> setLanguage(String lang) async {
    language = lang == "en" ? "en" : "ar";
    notifyListeners();
    await _persist();
    await _pushProfile();
  }

  /// Wipes links, keys and settings (language kept). When signed in the
  /// cloud copy is wiped too, otherwise sync would restore everything.
  Future<void> clearAllData() async {
    final linksCol = _linksCol;
    if (linksCol != null) {
      try {
        final snap = await linksCol.get();
        final batch = _db!.batch();
        for (final doc in snap.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      } catch (_) {
        _markSyncError();
      }
    }
    links = const [];
    _keys = {};
    _pendingCipher = {};
    _domains = {};
    defaultProvider = "cuttly";
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLinks);
    await prefs.remove(_kKeys);
    await prefs.remove(_kDomains);
    await prefs.remove(_kDefault);
    await prefs.remove(_kDeviceKey);
    _deviceKeyBytes = null;
    await _pushProfile();
  }
}
