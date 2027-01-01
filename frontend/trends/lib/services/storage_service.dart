import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/trend_item.dart';

/// Local persistence for bookmarks and region — no backend required.
class StorageService {
  static const _bookmarksKey = 'bookmarks';
  static const _regionKey = 'region';

  static Future<List<TrendItem>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_bookmarksKey) ?? [];
    return raw
        .map((s) => TrendItem.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveBookmarks(List<TrendItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _bookmarksKey,
      items.map((i) => jsonEncode(i.toJson())).toList(),
    );
  }

  static Future<String> loadRegion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_regionKey) ?? 'US';
  }

  static Future<void> saveRegion(String region) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_regionKey, region);
  }
}
