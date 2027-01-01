import 'package:flutter/material.dart';

/// Per-source brand colors and icons used across feed chips and cards.
class SourceStyle {
  static Color color(String source) => switch (source) {
        'YouTube' => const Color(0xFFFF0000),
        'Reddit' => const Color(0xFFFF5700),
        'Google' => const Color(0xFF4285F4),
        'Music' => const Color(0xFF1DB954),
        'HN' => const Color(0xFFFF6600),
        'TMDb' => const Color(0xFF01B4E4),
        'News' => const Color(0xFF00A884),
        _ => Colors.grey,
      };

  static IconData icon(String source) => switch (source) {
        'YouTube' => Icons.play_circle_outline,
        'Reddit' => Icons.forum_outlined,
        'Google' => Icons.trending_up,
        'Music' => Icons.music_note_outlined,
        'HN' => Icons.code,
        'TMDb' => Icons.movie_outlined,
        'News' => Icons.article_outlined,
        _ => Icons.public,
      };
}
