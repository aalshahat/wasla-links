import "dart:convert";

import "package:http/http.dart" as http;

import "shortener_provider.dart";

/// TinyURL developer API.
/// Docs: https://tinyurl.com/app/dev
/// POST https://api.tinyurl.com/create
///   Authorization: Bearer TOKEN, JSON {"url": "...", "domain": "tinyurl.com",
///   "alias": "optional"} -> {"data": {"tiny_url": "...", "alias": "..."}}
/// Analytics require a paid plan, so stats are not fetched here.
///
/// CORS note (web): not documented as browser-CORS friendly; if web calls
/// are blocked, route through a proxy. TODO(web-proxy): verify in browser.
class TinyUrlProvider extends ShortenerProvider {
  @override
  String get id => "tinyurl";
  @override
  String get displayName => "TinyURL";
  @override
  String get keyHintAr =>
      "اعمل API Token من صفحة المطورين في حساب TinyURL وفعّل صلاحية إنشاء الروابط.";

  @override
  String get helpUrl => "https://tinyurl.com/app/dev";

  @override
  Future<ShortenResult> shorten({
    required String apiKey,
    required String longUrl,
    String? alias,
    String? domain,
  }) async {
    final payload = <String, dynamic>{
      "url": longUrl,
      "domain": (domain == null || domain.isEmpty) ? "tinyurl.com" : domain,
      if (alias != null && alias.isNotEmpty) "alias": alias,
    };
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse("https://api.tinyurl.com/create"),
            headers: {
              "Authorization": "Bearer $apiKey",
              "Content-Type": "application/json",
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 25));
    } catch (_) {
      throw const ProviderException(ShortenerProvider.networkErrorAr);
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = body["data"] as Map<String, dynamic>?;
    if ((res.statusCode == 200 || res.statusCode == 201) &&
        data?["tiny_url"] != null) {
      return ShortenResult(
        shortUrl: data!["tiny_url"] as String,
        alias: data["alias"] as String? ?? alias,
      );
    }
    final errors = (body["errors"] as List?)?.join(" ") ?? "";
    if (errors.toLowerCase().contains("alias")) {
      throw const ProviderException(
          "الاسم المخصص مستخدم قبل كده. اختار اسم تاني.");
    }
    throw ProviderException(
      ShortenerProvider.arabicHttpError(res.statusCode, displayName),
      statusCode: res.statusCode,
    );
  }
}
