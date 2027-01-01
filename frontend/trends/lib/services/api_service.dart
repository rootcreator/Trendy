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
        // YouTube returns viewCount as a string, not a number
        final views = int.tryParse('${v['statistics']?['viewCount'] ?? ''}');
        return TrendItem(
          title: s['title'] ?? '',
          description: s['description'] ?? '',
          url: 'https://www.youtube.com/watch?v=$id',
          videoUrl: 'https://www.youtube.com/watch?v=$id',
          source: 'YouTube',
          provider: s['channelTitle'] as String?,
          imageUrl: s['thumbnails']?['high']?['url'] as String?,
          score: views?.toDouble(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Top Reddit submissions via pullpush.io — reddit.com blocks app traffic
  /// with 403s, this archive API exposes the same submission objects.
  static Future<List<TrendItem>> fetchRedditHot() async {
    try {
      final uri = Uri.parse('https://api.pullpush.io/reddit/search/submission').replace(
        queryParameters: {'size': '25', 'sort': 'desc', 'sort_type': 'score'},
      );
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body)['data'] as List? ?? [];
      return data.map((d) {
        final thumb = d['thumbnail'] as String?;
        return TrendItem(
          title: d['title'] ?? '',
          description: d['selftext'] ?? '',
          url: 'https://www.reddit.com${d['permalink']}',
          source: 'Reddit',
          provider: 'r/${d['subreddit']}',
          imageUrl: thumb != null && thumb.startsWith('http') ? thumb : null,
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
        String? findText(String local) {
          for (final e in item.descendants.whereType<xml.XmlElement>()) {
            if (e.name.local == local && e.innerText.isNotEmpty) return e.innerText;
          }
          return null;
        }

        final title = item.findElements('title').firstOrNull?.innerText ?? '';
        final traffic = findText('approx_traffic');
        return TrendItem(
          title: title,
          description: traffic != null ? 'Trending · ~$traffic searches' : 'Trending search',
          url: 'https://trends.google.com/trends/explore?q=${Uri.encodeComponent(title)}',
          source: 'Google',
          provider: findText('picture_source'),
          imageUrl: findText('picture'),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> fetchTwitterTrends() => fetchHackerNews();

  /// Hacker News front page via the Algolia HN API — free, no key, single
  /// request (replaces the Twitter trends source whose RapidAPI key has no
  /// subscription).
  static Future<List<TrendItem>> fetchHackerNews() async {
    try {
      final res = await http
          .get(Uri.parse('https://hn.algolia.com/api/v1/search?tags=front_page&hitsPerPage=30'),
              headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final hits = jsonDecode(res.body)['hits'] as List? ?? [];
      return hits.map((h) => TrendItem(
            title: h['title'] ?? '',
            description: '${h['num_comments'] ?? 0} comments',
            url: h['url'] ?? 'https://news.ycombinator.com/item?id=${h['objectID']}',
            source: 'HN',
            provider: 'Y Combinator',
            score: (h['points'] as num?)?.toDouble(),
          )).toList();
    } catch (_) {
      return [];
    }
  }

  /// Top music albums via the iTunes RSS feed — free, no key. Replaces
  /// Spotify, whose app credentials now require a Premium subscription
  /// for catalog endpoints.
  static Future<List<TrendItem>> fetchMusicReleases(String country) async {
    try {
      final res = await http
          .get(Uri.parse('https://itunes.apple.com/${country.toLowerCase()}/rss/topalbums/limit=50/json'),
              headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      var entries = jsonDecode(res.body)['feed']?['entry'];
      if (entries is Map) entries = [entries];
      if (entries is! List) return [];
      return entries.where((e) => e['im:artist'] != null).map((e) {
        final images = e['im:image'] as List? ?? [];
        return TrendItem(
          title: e['im:name']?['label'] ?? '',
          description: 'Artist: ${e['im:artist']?['label'] ?? ''}',
          url: e['link']?['attributes']?['href'] ?? '',
          source: 'Music',
          provider: 'Apple Music',
          imageUrl: images.isNotEmpty ? images.last['label'] as String? : null,
        );
      }).toList();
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
            source: 'News',
            provider: a['source']?['name'] as String?,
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
      final uri = Uri.parse('https://api.pullpush.io/reddit/search/submission').replace(queryParameters: {
        'q': q,
        'size': '10',
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body)['data'] as List? ?? [];
      return data.map((d) {
        final thumb = d['thumbnail'] as String?;
        return TrendItem(
          title: d['title'] ?? '',
          description: d['selftext'] ?? '',
          url: 'https://www.reddit.com${d['permalink']}',
          source: 'Reddit',
          provider: 'r/${d['subreddit']}',
          imageUrl: thumb != null && thumb.startsWith('http') ? thumb : null,
          score: (d['score'] as num?)?.toDouble(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<TrendItem>> searchMusic(String q) async {
    try {
      final uri = Uri.parse('https://itunes.apple.com/search').replace(queryParameters: {
        'term': q,
        'entity': 'song',
        'limit': '10',
        'country': 'US',
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return [];
      final results = jsonDecode(res.body)['results'] as List? ?? [];
      return results.map((t) => TrendItem(
            title: t['trackName'] ?? '',
            description: 'Artist: ${t['artistName'] ?? ''}',
            url: t['trackViewUrl'] ?? '',
            source: 'Music',
            provider: 'Apple Music',
            imageUrl: (t['artworkUrl100'] as String?)?.replaceAll('100x100bb', '600x600bb'),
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
      searchMusic(q),
      Future.value([
        TrendItem(
          title: q,
          description: 'Search interest over time on Google Trends',
          url: 'https://trends.google.com/trends/explore?q=${Uri.encodeComponent(q)}',
          source: 'Google',
          provider: 'Google Trends',
        ),
      ]),
    ]);
    return {
      'News': results[0],
      'YouTube': results[1],
      'Reddit': results[2],
      'Music': results[3],
      'Google': results[4],
    };
  }

  // ---------- Finance ----------

  /// Returns {symbol, price, change, changePercent} or null.
  /// Uses GLOBAL_QUOTE — free-tier keys no longer get TIME_SERIES_INTRADAY.
  static Future<Map<String, dynamic>?> fetchStock(String symbol) async {
    try {
      final uri = Uri.parse('https://www.alphavantage.co/query').replace(queryParameters: {
        'function': 'GLOBAL_QUOTE',
        'symbol': symbol,
        'apikey': ApiConfig.alphaVantageKey,
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final quote = jsonDecode(res.body)['Global Quote'] as Map<String, dynamic>?;
      if (quote == null) return null;
      final price = double.tryParse('${quote['05. price'] ?? ''}');
      if (price == null || price == 0) return null;
      final change = double.tryParse('${quote['09. change'] ?? ''}') ?? 0;
      final pctRaw = '${quote['10. change percent'] ?? ''}'.replaceAll('%', '').replaceAll('+', '');
      return {
        'symbol': quote['01. symbol'] ?? symbol,
        'price': price,
        'change': change,
        'changePercent': double.tryParse(pctRaw),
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
