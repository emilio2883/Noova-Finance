import 'dart:convert';
import 'dart:io';

/// A market quote normalized to bps.
class Quote {
  final String ticker;
  final int priceBps;
  final int changePctBps;
  final String currency;
  final DateTime asOf;
  const Quote({
    required this.ticker,
    required this.priceBps,
    required this.changePctBps,
    required this.currency,
    required this.asOf,
  });
}

/// Privacy: only tickers leave the device.
abstract class QuoteProvider {
  bool get configured;
  Future<Quote?> quote(String ticker);
}

/// Finnhub quote provider. Key via --dart-define=FINNHUB_API_KEY=...
/// Without a key it is a no-op ("no configurado").
class FinnhubQuoteProvider implements QuoteProvider {
  final String apiKey;
  FinnhubQuoteProvider({String? apiKey})
      : apiKey = apiKey ?? const String.fromEnvironment('FINNHUB_API_KEY');

  @override
  bool get configured => apiKey.trim().isNotEmpty;

  @override
  Future<Quote?> quote(String ticker) async {
    if (!configured) return null;
    final client = HttpClient();
    try {
      final uri = Uri.https('finnhub.io', '/api/v1/quote',
          {'symbol': ticker.toUpperCase(), 'token': apiKey});
      final req = await client.getUrl(uri).timeout(const Duration(seconds: 8));
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join();
      final m = jsonDecode(body) as Map<String, dynamic>;
      final c = (m['c'] as num?)?.toDouble() ?? 0;
      final dp = (m['dp'] as num?)?.toDouble() ?? 0;
      if (c <= 0) return null;
      return Quote(
        ticker: ticker.toUpperCase(),
        priceBps: (c * 10000).round(),
        changePctBps: (dp * 100).round(),
        currency: 'USD',
        asOf: DateTime.now(),
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

/// Optional Cloudflare Worker proxy (Yahoo behind). Expects {c, dp}.
class CloudflareQuoteProvider implements QuoteProvider {
  final String baseUrl;
  CloudflareQuoteProvider(this.baseUrl);
  @override
  bool get configured => baseUrl.trim().isNotEmpty;
  @override
  Future<Quote?> quote(String ticker) async {
    if (!configured) return null;
    final client = HttpClient();
    try {
      final uri =
          Uri.parse('$baseUrl/quote?symbol=${ticker.toUpperCase()}');
      final req = await client.getUrl(uri).timeout(const Duration(seconds: 8));
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join();
      final m = jsonDecode(body) as Map<String, dynamic>;
      final c = (m['c'] as num?)?.toDouble() ?? 0;
      final dp = (m['dp'] as num?)?.toDouble() ?? 0;
      if (c <= 0) return null;
      return Quote(
        ticker: ticker.toUpperCase(),
        priceBps: (c * 10000).round(),
        changePctBps: (dp * 100).round(),
        currency: 'USD',
        asOf: DateTime.now(),
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
