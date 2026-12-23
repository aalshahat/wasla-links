import "dart:convert";

import "package:flutter/foundation.dart" show kIsWeb;
import "package:http/http.dart" as http;

import "shortener_provider.dart";

/// Cuttly Regular API.
/// Docs: https://cutt.ly/api-documentation/regular-api
/// GET https://cutt.ly/api/api.php?key=KEY&short=URL&name=ALIAS
/// Success: {"url": {"status": 7, "shortLink": "...", ...}}
/// Stats:   same endpoint with &stats=SHORT_URL
///
/// CORS: Cuttly sends no CORS headers, so browsers block direct calls.
/// On web we route through the existing Vercel proxy
/// (https://wasla-links.vercel.app/api/cuttly); on mobile we call Cuttly
/// directly. The proxy forwards the user's key per-request and stores nothing.
class CuttlyProvider extends ShortenerProvider {
  static const _direct = "https://cutt.ly/api/api.php";
  static const _webProxy = "https://wasla-links.vercel.app/api/cuttly";

  String get _endpoint => kIsWeb ? _webProxy : _direct;

  @override
  String get id => "cuttly";
  @override
  String get displayName => "Cuttly";
  @override
  String get keyHintAr =>
      "هتلاقي مفتاحك في حساب Cuttly من صفحة Edit Account.";
  @override
  @override
  String get helpUrl => "https://cutt.ly/edit";
  @override
  bool get supportsStats => true;

  @override
  Future<ShortenResult> shorten({
    required String apiKey,
    required String longUrl,
    String? alias,
    String? domain,
  }) async {
    final uri = Uri.parse(_endpoint).replace(queryParameters: {
      "key": apiKey,
      "short": longUrl,
      if (alias != null && alias.isNotEmpty) "name": alias,
      if (domain != null && domain.isNotEmpty) "userDomain": "1",
    });
    final Map<String, dynamic> body;
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 25));
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw const ProviderException(ShortenerProvider.networkErrorAr);
    }
    final url = body["url"] as Map<String, dynamic>?;
    final status = (url?["status"] as num?)?.toInt();
    if (status == 7 && url?["shortLink"] != null) {
      return ShortenResult(
        shortUrl: url!["shortLink"] as String,
        alias: alias,
        title: url["title"] as String?,
      );
    }
    throw ProviderException(_statusMessage(status));
  }

  String _statusMessage(int? status) {
    switch (status) {
      case 1:
        return "الرابط ده اتقصّر قبل كده بنفس الاسم.";
      case 2:
        return "الرابط المدخل غير صحيح.";
      case 3:
        return "الاسم المخصص مستخدم قبل كده. اختار اسم تاني.";
      case 4:
        return "مفتاح الـ API بتاع Cuttly غير صحيح. راجعه من صفحة المنصات.";
      case 5:
        return "الرابط ده محظور عند Cuttly ومش هيتقصّر.";
      case 6:
        return "الرابط ده من نطاق محظور عند Cuttly.";
      case 8:
        return "وصلت لحد طلبات خطتك في Cuttly. استنى دقيقة وحاول تاني.";
      default:
        return "Cuttly رفض الطلب. اتأكد من الرابط والمفتاح وحاول تاني.";
    }
  }

  @override
  Future<LinkStats?> fetchStats({
    required String apiKey,
    required String shortUrl,
    String? providerLinkId,
  }) async {
    final uri = Uri.parse(_endpoint).replace(queryParameters: {
      "key": apiKey,
      "stats": shortUrl,
    });
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 25));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final stats = body["stats"] as Map<String, dynamic>?;
      final clicks = (stats?["clicks"] as num?)?.toInt();
      if (clicks == null) return null;
      return LinkStats(clicks: clicks);
    } catch (_) {
      return null;
    }
  }
}
