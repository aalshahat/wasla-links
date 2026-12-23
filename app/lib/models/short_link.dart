/// One shortened link, stored locally on the device only.
class ShortLink {
  const ShortLink({
    this.id,
    required this.shortUrl,
    required this.longUrl,
    required this.provider,
    this.alias,
    required this.createdAt,
    this.clicks = 0,
    this.title,
    this.providerLinkId,
  });

  final String? id;
  final String shortUrl;
  final String longUrl;

  /// Provider id: cuttly | bitly | tinyurl | shortio
  final String provider;
  String get providerId => provider;
  final String? alias;
  final DateTime createdAt;
  final int clicks;
  final String? title;
  final String? providerLinkId;

  ShortLink copyWith({String? id, int? clicks}) => ShortLink(
        id: id ?? this.id,
        shortUrl: shortUrl,
        longUrl: longUrl,
        provider: provider,
        alias: alias,
        createdAt: createdAt,
        clicks: clicks ?? this.clicks,
        title: title,
        providerLinkId: providerLinkId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'shortUrl': shortUrl,
        'longUrl': longUrl,
        'provider': provider,
        'alias': alias,
        'createdAt': createdAt.toIso8601String(),
        'clicks': clicks,
        'title': title,
        'providerLinkId': providerLinkId,
      };

  factory ShortLink.fromJson(Map<String, dynamic> j) => ShortLink(
        id: j['id'] as String?,
        shortUrl: j['shortUrl'] as String,
        longUrl: j['longUrl'] as String,
        provider: j['provider'] as String,
        alias: j['alias'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        clicks: (j['clicks'] as num?)?.toInt() ?? 0,
        title: j['title'] as String?,
        providerLinkId: j['providerLinkId'] as String?,
      );
}
