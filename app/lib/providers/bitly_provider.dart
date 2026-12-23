import "dart:convert";

import "package:http/http.dart" as http;

import "shortener_provider.dart";

/// Bitly API v4.
/// Docs: https://dev.bitly.com
/// POST https://api-ssl.bitly.com/v4/shorten
///   Authorization: Bearer TOKEN, JSON {"long_url": "...", "domain": "bit.ly"}
///   -> {"link": "https://bit.ly/xxxx", "id": "bit.ly/xxxx", ...}
/// Custom back-half needs POST /v4/bitlinks with "keyword" (paid plans).
/// Stats: GET /v4/bitlinks/{id}/clicks/summary -> {"total_clicks": n}
///
/// CORS note (web): Bitly's API is not documented as browser-CORS friendly;
/// if web calls are blocked, route through a proxy like Cuttly's. Mobile
/// calls go direct. TODO(web-proxy): verify in browser and proxy if needed.
class BitlyProvider extends ShortenerProvider {
  static const _base = "https://api-ssl.bitly.com/v4";

  @override
  String get id => "bitly";
  @override
  String get displayName => "Bitly";
  @override
  String get keyHintAr =>
      "اعمل Access Token من إعدادات Bitly: Settings ثم Developer ثم API.";
  @override
  @override
  String get helpUrl => "https://app.bitly.com/settings/api/";
  @override
  bool get supportsStats => true;

  Map<String, String> _headers(String apiKey) => {
        "Authorization": "Bearer $apiKey",
        "Content-Type": "application/json",
      };

  @override
  Future<ShortenResult> shorten({
    required String apiKey,
    required String longUrl,
    String? alias,
    String? domain,
  }) async {
    final useKeyword = alias != null && alias.isNotEmpty;
    final uri = Uri.parse(useKeyword ? "$_base/bitlinks" : "$_base/shorten");
    final payload = <String, dynamic>{
      "long_url": longUrl,
      if (domain != null && domain.isNotEmpty) "domain": domain,
      if (useKeyword) "keyword": alias,
    };
    final http.Response res;
    try {
      res = await http
          .post(uri, headers: _headers(apiKey), body: jsonEncode(payload))
          .timeout(const Duration(seconds: 25));
    } catch (_) {
      throw const ProviderException(ShortenerProvider.networkErrorAr);
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200 || res.statusCode == 201) {
      return ShortenResult(
        shortUrl: body["link"] as String,
        alias: alias,
        title: body["title"] as String?,
        providerLinkId: body["id"] as String?,
      );
    }
    throw ProviderException(
      ShortenerProvider.arabicHttpError(res.statusCode, displayName),
      statusCode: res.statusCode,
    );
  }

  @override
  Future<LinkStats?> fetchStats({
    required String apiKey,
    required String shortUrl,
    String? providerLinkId,
  }) async {
    final bitlinkId = providerLinkId ??
        shortUrl.replaceFirst(RegExp(r"^https?://"), "");
    final uri = Uri.parse(
      "$_base/bitlinks/${Uri.encodeComponent(bitlinkId)}/clicks/summary",
    );
    try {
      final res = await http
          .get(uri, headers: _headers(apiKey))
          .timeout(const Duration(seconds: 25));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final clicks = (body["total_clicks"] as num?)?.toInt();
      return clicks == null ? null : LinkStats(clicks: clicks);
    } catch (_) {
      return null;
    }
  }
}
