import "bitly_provider.dart";
import "cuttly_provider.dart";
import "shortener_provider.dart";
import "shortio_provider.dart";
import "tinyurl_provider.dart";

/// All supported providers, in display order.
final List<ShortenerProvider> allProviders = [
  CuttlyProvider(),
  BitlyProvider(),
  TinyUrlProvider(),
  ShortIoProvider(),
];

ShortenerProvider providerById(String id) =>
    allProviders.firstWhere((p) => p.id == id, orElse: () => allProviders.first);
