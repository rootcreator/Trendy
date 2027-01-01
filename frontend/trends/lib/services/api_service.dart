import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart' as xml;

import '../config.dart';
import '../models/trend_item.dart';

/// All third-party trend/finance API clients. Every method is defensive:
/// failures return an empty list/map rather than throwing, so one dead
/// source never breaks the whole feed.
class ApiService {
  static const _headers = {'User-Agent': 'TrendyApp/1.0'};

  // ---------- Feed sources ----------

  static Future<List<TrendItem>> fetchYouTube(String region) async {
    try {
      final uri = Uri.parse('https://www.googleapis.com/youtube/v3/videos').replace(
        queryParameters: {
          'part': 'snippet,statistics',
          'chart': 'mostPopular',
          'regionCode': region,
          'maxResults': '25',
          'key': ApiConfig.youTubeKey,
        },
      );
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final items = (jsonDecode(res.body)['items'] as List? ?? []);
      return items.map((v) {
        final s = v['snippet'] as Map<String, dynamic>;
        final id = v['id'] as String;
        return TrendItem(
          title: s['title'] ?? '',
          description: s['description'] ?? '',
          url: 'https://www.youtube.com/watch?v=$id',
          videoUrl: 'https://www.youtube.com/watch?v=$id',
          source: 'YouTube',
          imageUrl: s['thumbnails']?['high']?['url'] as String?,
          score: (v['statistics']?['viewCount'] as num?)?.toDouble(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> fetchRedditHot() async =>
      _fetchReddit('https://www.reddit.com/r/all/hot.json?limit=25');

  static Future<List<TrendItem>> _fetchReddit(String url) async {
    try {
      final res = await http.get(Uri.parse(url), headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final children = jsonDecode(res.body)['data']?['children'] as List? ?? [];
      return children.map((c) {
        final d = c['data'] as Map<String, dynamic>;
        return TrendItem(
          title: d['title'] ?? '',
          description: d['selftext'] ?? '',
          url: 'https://www.reddit.com${d['permalink']}',
          source: 'Reddit',
          imageUrl: (d['thumbnail'] as String?)?.startsWith('http') == true ? d['thumbnail'] : null,
          score: (d['score'] as num?)?.toDouble(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Google Trends daily trending searches via the public RSS feed (no key).
  static Future<List<TrendItem>> fetchGoogleTrends(String region) async {
    try {
      final res = await http
          .get(Uri.parse('https://trends.google.com/trending/rss?geo=$region'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final doc = xml.XmlDocument.parse(res.body);
      return doc.findAllElements('item').map((item) {
        final title = item.findElements('title').firstOrNull?.innerText ?? '';
        return TrendItem(
          title: title,
          description: 'Trending search',
          url: 'https://trends.google.com/trends/explore?q=${Uri.encodeComponent(title)}',
          source: 'Google',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> fetchTwitterTrends() async {
    try {
      final res = await http.get(
        Uri.parse('https://twitter-api45.p.rapidapi.com/trends.php?country=Worldwide'),
        headers: {
          'x-rapidapi-key': ApiConfig.twitterRapidApiKey,
          'x-rapidapi-host': 'twitter-api45.p.rapidapi.com',
        },
      ).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final trends = jsonDecode(res.body)['trends'] as List? ?? [];
      return trends.map((t) => TrendItem(
            title: t['name'] ?? '',
            description: 'Tweet volume: ${t['tweet_volume'] ?? 'N/A'}',
            url: t['url'] ?? '#',
            source: 'Twitter',
          )).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<String?> _spotifyToken() async {
    try {
      final creds = base64Encode(utf8.encode('${ApiConfig.spotifyId}:${ApiConfig.spotifySecret}'));
      final res = await http.post(
        Uri.parse('https://accounts.spotify.com/api/token'),
        headers: {'Authorization': 'Basic $creds'},
        body: {'grant_type': 'client_credentials'},
      ).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body)['access_token'] as String?;
    } catch (_) {
      return null;
    }
  }

  static Future<List<TrendItem>> fetchSpotifyReleases(String country) async {
    final token = await _spotifyToken();
    if (token == null) return [];
    try {
      final res = await http.get(
        Uri.parse('https://api.spotify.com/v1/browse/new-releases?country=$country&limit=50'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final items = jsonDecode(res.body)['albums']?['items'] as List? ?? [];
      final cc = country.toLowerCase();
      return items.where((a) {
        final markets = (a['available_markets'] as List? ?? []).cast<String>();
        return markets.contains(cc);
      }).map((a) => TrendItem(
            title: a['name'] ?? '',
            description: 'Artist: ${(a['artists'] as List? ?? []).map((x) => x['name']).join(', ')}',
            url: a['external_urls']?['spotify'] ?? '',
            source: 'Spotify',
            imageUrl: (a['images'] as List?)?.isNotEmpty == true ? a['images'][0]['url'] : null,
          )).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> fetchTmdb() async {
    try {
      Future<List<TrendItem>> get(String kind) async {
        final res = await http.get(
          Uri.parse('https://api.themoviedb.org/3/$kind/popular?api_key=${ApiConfig.tmdbKey}&language=en-US&page=1'),
          headers: _headers,
        ).timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) return [];
        final results = jsonDecode(res.body)['results'] as List? ?? [];
        return results.take(25).map((m) {
          final isMovie = kind == 'movie';
          final id = m['id'];
          return TrendItem(
            title: m['title'] ?? m['name'] ?? '',
            description: m['overview'] ?? '',
            url: 'https://www.themoviedb.org/${isMovie ? 'movie' : 'tv'}/$id',
            source: 'TMDb',
            imageUrl: m['poster_path'] != null ? 'https://image.tmdb.org/t/p/w500${m['poster_path']}' : null,
          );
        }).toList();
      }

      final results = await Future.wait([get('movie'), get('tv')]);
      return [...results[0], ...results[1]];
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> fetchNews({String? query}) async {
    try {
      final base = query == null || query.isEmpty
          ? 'https://newsapi.org/v2/top-headlines'
          : 'https://newsapi.org/v2/everything';
      final params = query == null || query.isEmpty
          ? {'sources': ApiConfig.newsSources, 'language': 'en', 'pageSize': '50'}
          : {'q': query, 'language': 'en', 'sortBy': 'relevancy', 'pageSize': '30'};
      final uri = Uri.parse('$base?apiKey=${ApiConfig.newsApiKey}&${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}');
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final articles = jsonDecode(res.body)['articles'] as List? ?? [];
      return articles.map((a) => TrendItem(
            title: a['title'] ?? '',
            description: a['description'] ?? '',
            url: a['url'] ?? '',
            source: a['source']?['name'] ?? 'News',
            imageUrl: a['urlToImage'] as String?,
          )).toList();
    } catch (_) {
      return [];
    }
  }

  // ---------- Search ----------

  static Future<List<TrendItem>> searchYouTube(String q, String region) async {
    try {
      final uri = Uri.parse('https://www.googleapis.com/youtube/v3/search').replace(queryParameters: {
        'part': 'snippet',
        'q': q,
        'type': 'video',
        'regionCode': region,
        'maxResults': '10',
        'order': 'relevance',
        'key': ApiConfig.youTubeKey,
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final items = jsonDecode(res.body)['items'] as List? ?? [];
      return items.map((v) {
        final s = v['snippet'] as Map<String, dynamic>;
        final id = v['id']?['videoId'] ?? '';
        return TrendItem(
          title: s['title'] ?? '',
          description: s['description'] ?? '',
          url: 'https://www.youtube.com/watch?v=$id',
          source: 'YouTube',
          imageUrl: s['thumbnails']?['high']?['url'] as String?,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> searchReddit(String q) async {
    try {
      final uri = Uri.parse('https://www.reddit.com/r/all/search.json').replace(queryParameters: {
        'q': q,
        'sort': 'relevance',
        'limit': '10',
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final children = jsonDecode(res.body)['data']?['children'] as List? ?? [];
      return children.map((c) {
        final d = c['data'] as Map<String, dynamic>;
        return TrendItem(
          title: d['title'] ?? '',
          description: d['selftext'] ?? '',
          url: 'https://www.reddit.com${d['permalink']}',
          source: 'Reddit',
          imageUrl: (d['thumbnail'] as String?)?.startsWith('http') == true ? d['thumbnail'] : null,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> searchSpotify(String q) async {
    final token = await _spotifyToken();
    if (token == null) return [];
    try {
      final uri = Uri.parse('https://api.spotify.com/v1/search').replace(queryParameters: {
        'q': q,
        'type': 'track',
        'limit': '10',
      });
      final res = await http.get(uri, headers: {'Authorization': 'Bearer $token'}).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final tracks = jsonDecode(res.body)['tracks']?['items'] as List? ?? [];
      return tracks.map((t) => TrendItem(
            title: t['name'] ?? '',
            description: 'Artist: ${(t['artists'] as List? ?? []).map((x) => x['name']).join(', ')}',
            url: t['external_urls']?['spotify'] ?? '',
            source: 'Spotify',
            imageUrl: (t['album']?['images'] as List?)?.isNotEmpty == true ? t['album']['images'][0]['url'] : null,
          )).toList();
    } catch (_) {
      return [];
    }
  }

  /// Returns {sourceName: [items]} like the Django unified_search.
  static Future<Map<String, List<TrendItem>>> unifiedSearch(String q, String region) async {
    final results = await Future.wait([
      fetchNews(query: q),
      searchYouTube(q, region),
      searchReddit(q),
      searchSpotify(q),
      Future.value([
        TrendItem(
          title: q,
          description: 'Search interest over time on Google Trends',
          url: 'https://trends.google.com/trends/explore?q=${Uri.encodeComponent(q)}',
          source: 'Google',
        ),
      ]),
    ]);
    return {
      'News': results[0],
      'YouTube': results[1],
      'Reddit': results[2],
      'Spotify': results[3],
      'Google': results[4],
    };
  }

  // ---------- Finance ----------

  /// Returns {symbol, price, change, changePercent} or null.
  static Future<Map<String, dynamic>?> fetchStock(String symbol) async {
    try {
      final uri = Uri.parse('https://www.alphavantage.co/query').replace(queryParameters: {
        'function': 'TIME_SERIES_INTRADAY',
        'symbol': symbol,
        'interval': '1min',
        'apikey': ApiConfig.alphaVantageKey,
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body);
      final series = data['Time Series (1min)'] as Map<String, dynamic>?;
      if (series == null || series.isEmpty) return null;
      final points = series.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
      if (points.length < 2) return null;
      final price = double.tryParse(points[0].value['1. open'] ?? '') ?? 0;
      final prevClose = double.tryParse(points[1].value['4. close'] ?? '') ?? 0;
      if (prevClose == 0) return null;
      final change = price - prevClose;
      return {
        'symbol': symbol,
        'price': price,
        'change': change,
        'changePercent': change / prevClose * 100,
      };
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> fetchCrypto(String symbol) async {
    try {
      final uri = Uri.parse('https://pro-api.coinmarketcap.com/v1/cryptocurrency/quotes/latest')
          .replace(queryParameters: {'symbol': symbol});
      final res = await http.get(uri, headers: {
        'Accepts': 'application/json',
        'X-CMC_PRO_API_KEY': ApiConfig.coinMarketCapKey,
      }).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final quote = jsonDecode(res.body)['data']?[symbol.toUpperCase()]?['quote']?['USD'];
      if (quote == null) return null;
      final price = (quote['price'] as num?)?.toDouble();
      if (price == null) return null;
      final pct = (quote['percent_change_24h'] as num?)?.toDouble();
      return {
        'symbol': symbol.toUpperCase(),
        'price': price,
        'change': pct != null ? price * pct / 100 : null,
        'changePercent': pct,
      };
    } catch (_) {
      return null;
    }
  }
}
