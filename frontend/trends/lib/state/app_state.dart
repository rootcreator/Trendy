import 'package:flutter/foundation.dart';

import '../models/trend_item.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  String _region = 'US';
  List<TrendItem> _bookmarks = [];
  List<TrendItem> _feed = [];
  bool _feedLoading = false;
  String? _feedError;

  String get region => _region;
  List<TrendItem> get bookmarks => List.unmodifiable(_bookmarks);
  List<TrendItem> get feed => List.unmodifiable(_feed);
  bool get feedLoading => _feedLoading;
  String? get feedError => _feedError;

  Future<void> init() async {
    _region = await StorageService.loadRegion();
    _bookmarks = await StorageService.loadBookmarks();
    notifyListeners();
    await refreshFeed();
  }

  Future<void> setRegion(String region) async {
    _region = region;
    await StorageService.saveRegion(region);
    notifyListeners();
    await refreshFeed();
  }

  bool isBookmarked(TrendItem item) =>
      _bookmarks.any((b) => b.url == item.url);

  Future<void> toggleBookmark(TrendItem item) async {
    if (isBookmarked(item)) {
      _bookmarks.removeWhere((b) => b.url == item.url);
    } else {
      _bookmarks.insert(0, item);
    }
    await StorageService.saveBookmarks(_bookmarks);
    notifyListeners();
  }

  Future<void> removeBookmark(TrendItem item) async {
    _bookmarks.removeWhere((b) => b.url == item.url);
    await StorageService.saveBookmarks(_bookmarks);
    notifyListeners();
  }

  /// Aggregates all feed sources in parallel. Individual source failures
  /// yield empty lists, so the feed still renders with whatever succeeded.
  Future<void> refreshFeed() async {
    _feedLoading = true;
    _feedError = null;
    notifyListeners();

    final results = await Future.wait([
      ApiService.fetchYouTube(_region),
      ApiService.fetchRedditHot(),
      ApiService.fetchGoogleTrends(_region),
      ApiService.fetchSpotifyReleases(_region),
      ApiService.fetchTwitterTrends(),
      ApiService.fetchTmdb(),
      ApiService.fetchNews(),
    ]);

    _feed = results.expand((r) => r).toList()
      ..sort((a, b) => (b.score ?? 0).compareTo(a.score ?? 0));
    _feedLoading = false;
    if (_feed.isEmpty) _feedError = 'All sources failed — check your connection and API keys.';
    notifyListeners();
  }
}
