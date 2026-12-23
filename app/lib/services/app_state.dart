import "dart:convert";

import "package:flutter/foundation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../models/short_link.dart";

/// Central app state. NO accounts, NO cloud: provider keys, the selected
/// provider and link history live only on this device (shared_preferences).
class AppState extends ChangeNotifier {
  static const _kLinks = "wasla.links.v1";
  static const _kKeys = "wasla.providerKeys.v1";
  static const _kDomains = "wasla.providerDomains.v1";
  static const _kDefault = "wasla.defaultProvider.v1";
  static const _kLang = "wasla_lang";

  List<ShortLink> links = const [];
  Map<String, String> _keys = {};
  Map<String, String> _domains = {};
  String defaultProvider = "cuttly";
  String language = "ar"; // "ar" | "en"
  bool ready = false;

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
    _keys = _decodeMap(prefs.getString(_kKeys));
    _domains = _decodeMap(prefs.getString(_kDomains));
    defaultProvider = prefs.getString(_kDefault) ?? "cuttly";
    language = prefs.getString(_kLang) == "en" ? "en" : "ar";
    ready = true;
    notifyListeners();
  }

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
    await prefs.setString(_kKeys, jsonEncode(_keys));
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

  Future<ShortLink> addLink(ShortLink link) async {
    final saved = link.copyWith(
        id: DateTime.now().microsecondsSinceEpoch.toString());
    links = [saved, ...links];
    notifyListeners();
    await _persist();
    return saved;
  }

  Future<void> deleteLink(String linkId) async {
    links = links.where((l) => l.id != linkId).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> updateClicks(String linkId, int clicks) async {
    links = [
      for (final l in links) l.id == linkId ? l.copyWith(clicks: clicks) : l
    ];
    notifyListeners();
    await _persist();
  }

  Future<void> saveProviderKey(String providerId, String key) async {
    _keys[providerId] = key.trim();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteProviderKey(String providerId) async {
    _keys.remove(providerId);
    notifyListeners();
    await _persist();
  }

  Future<void> saveProviderDomain(String providerId, String domain) async {
    _domains[providerId] = domain.trim();
    notifyListeners();
    await _persist();
  }

  Future<void> setDefaultProvider(String providerId) async {
    defaultProvider = providerId;
    notifyListeners();
    await _persist();
  }

  Future<void> setLanguage(String lang) async {
    language = lang == "en" ? "en" : "ar";
    notifyListeners();
    await _persist();
  }

  /// Wipes links, keys and settings from this device (language is kept).
  Future<void> clearAllData() async {
    links = const [];
    _keys = {};
    _domains = {};
    defaultProvider = "cuttly";
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLinks);
    await prefs.remove(_kKeys);
    await prefs.remove(_kDomains);
    await prefs.remove(_kDefault);
  }
}
