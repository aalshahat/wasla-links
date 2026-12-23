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

/// Arabic, user-facing provider error.
class ProviderException implements Exception {
  const ProviderException(this.messageAr, {this.statusCode});
  final String messageAr;
  final int? statusCode;

  @override
  String toString() => messageAr;
}

abstract class ShortenerProvider {
  /// Stable id stored locally: cuttly | bitly | tinyurl | shortio
  String get id;

  /// Display name (Latin brand name is fine inside Arabic UI).
  String get displayName;

  /// Arabic hint: where the user finds their key.
  String get keyHintAr;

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

  /// Shared HTTP error -> Arabic message mapping.
  static String arabicHttpError(int statusCode, String providerName) {
    switch (statusCode) {
      case 400:
        return "الطلب غير صحيح. اتأكد من الرابط والاسم المخصص وحاول تاني.";
      case 401:
      case 403:
        return "مفتاح الـ API بتاع $providerName غير صحيح أو مش مفعّل. راجعه من صفحة المنصات.";
      case 402:
        return "خطتك في $providerName لا تشمل هذه الميزة أو وصلت لحد الخطة.";
      case 404:
        return "الرابط أو النطاق غير موجود في $providerName.";
      case 409:
        return "الاسم المخصص مستخدم قبل كده. اختار اسم تاني.";
      case 422:
        return "البيانات المرسلة غير مقبولة عند $providerName. راجع الرابط والاسم المخصص.";
      case 429:
        return "وصلت لحد طلبات $providerName. استنى شوية وحاول تاني.";
      default:
        return "حصل خطأ من $providerName (كود $statusCode). حاول تاني بعد شوية.";
    }
  }

  static const networkErrorAr =
      "معرفناش نوصل للمنصة. اتأكد من اتصالك بالإنترنت وحاول تاني.";
}
