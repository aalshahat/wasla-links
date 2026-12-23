/// Provider abstraction for URL-shortening platforms.
/// Every provider works with the *user's own* API key/token.
library;

class ShortenResult {
  const ShortenResult({
    required this.shortUrl,
    this.alias,
    this.title,
    this.providerLinkId,
  });

  final String shortUrl;
  final String? alias;
  final String? title;

  /// Provider-side identifier used for stats lookups when available.
  final String? providerLinkId;
}

class LinkStats {
  const LinkStats({required this.clicks, this.referrers = const {}});
  final int clicks;
  final Map<String, int> referrers;
}

/// User-facing provider error, localized at display time via AppStrings.
class ProviderException implements Exception {
  const ProviderException(this.errorKey, {this.providerName = "", this.statusCode});
  final String errorKey;
  final String providerName;
  final int? statusCode;

  @override
  String toString() => errorKey;
}

abstract class ShortenerProvider {
  /// Stable id stored locally: cuttly | bitly | tinyurl | shortio
  String get id;

  /// Display name (Latin brand name is fine inside Arabic UI).
  String get displayName;


  /// Official page where the user gets/manages their key.
  String get helpUrl;

  /// Whether a branded domain is required to create links (Short.io).
  bool get requiresDomain => false;

  /// Whether click statistics can be fetched through the API.
  bool get supportsStats => false;

  Future<ShortenResult> shorten({
    required String apiKey,
    required String longUrl,
    String? alias,
    String? domain,
  });

  /// Returns null when stats are not supported / not available.
  Future<LinkStats?> fetchStats({
    required String apiKey,
    required String shortUrl,
    String? providerLinkId,
  }) async =>
      null;

  /// Shared HTTP status -> localization key mapping.
  static String httpErrorKey(int statusCode) {
    switch (statusCode) {
      case 400:
        return "http_400";
      case 401:
      case 403:
        return "http_401";
      case 402:
        return "http_402";
      case 404:
        return "http_404";
      case 409:
        return "alias_taken";
      case 422:
        return "http_422";
      case 429:
        return "http_429";
      default:
        return "http_other";
    }
  }

  /// Maps an error response body to a limit-aware key when the provider
  /// says a plan/quota limit was hit; otherwise falls back to HTTP mapping.
  static String bodyErrorKey(int statusCode, String body,
      {bool usedAlias = false}) {
    final msg = body.toLowerCase();
    final limitHit = statusCode == 402 ||
        msg.contains("limit") ||
        msg.contains("quota") ||
        msg.contains("exceeded") ||
        msg.contains("monthly") ||
        msg.contains("upgrade");
    if (limitHit) return usedAlias ? "alias_limit" : "plan_limit";
    return httpErrorKey(statusCode);
  }

  static const networkErrorKey = "network";
}
