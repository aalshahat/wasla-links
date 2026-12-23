import "dart:convert";

import "package:http/http.dart" as http;

import "shortener_provider.dart";

/// Short.io API.
/// Docs: https://docs.short.io/api-reference
/// POST https://api.short.io/links
///   Authorization: SECRET_KEY   (raw key, NO "Bearer" prefix)
///   JSON {"domain": "your-domain.com", "originalURL": "...", "path": "alias"}
///   -> {"shortURL": "...", "secureShortURL": "...", "path": "...",
///       "idString": "..."}
/// A branded domain owned by the account is REQUIRED to create links.
/// Click statistics live on a separate host (https://statistics.short.io)
/// and need the domain id, so stats are not fetched in v1.
///
/// CORS note (web): Short.io offers a public key + POST /links/public for
/// browser use; the secret-key endpoint used here may be CORS-blocked on
/// web. TODO(web-proxy): verify; consider public-key flow for web builds.
class ShortIoProvider extends ShortenerProvider {
  @override
  String get id => "shortio";
  @override
  String get displayName => "Short.io";
  @override
  bool get requiresDomain => true;

  @override
  String get helpUrl => "https://app.short.io/settings/integrations/api-key";

  @override
  Future<ShortenResult> shorten({
    required String apiKey,
    required String longUrl,
    String? alias,
    String? domain,
  }) async {
    if (domain == null || domain.isEmpty) {
      throw const ProviderException("domain_required");
    }
    final payload = <String, dynamic>{
      "domain": domain,
      "originalURL": longUrl,
      if (alias != null && alias.isNotEmpty) "path": alias,
      "allowDuplicates": false,
    };
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse("https://api.short.io/links"),
            headers: {
              "Authorization": apiKey,
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 25));
    } catch (_) {
      throw const ProviderException(ShortenerProvider.networkErrorKey);
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200 || res.statusCode == 201) {
      final short = (body["secureShortURL"] ?? body["shortURL"]) as String?;
      if (short != null) {
        return ShortenResult(
          shortUrl: short,
          alias: body["path"] as String? ?? alias,
          title: body["title"] as String?,
          providerLinkId: body["idString"] as String?,
        );
      }
    }
    if (res.statusCode == 409) {
      throw const ProviderException("alias_taken_domain");
    }
    throw ProviderException(
      ShortenerProvider.bodyErrorKey(res.statusCode, res.body, usedAlias: alias != null && alias.isNotEmpty),
      providerName: displayName,
      statusCode: res.statusCode,
    );
  }
}
