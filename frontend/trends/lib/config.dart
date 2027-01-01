/// API keys and endpoints. This app is fully standalone — it calls the
/// third-party APIs directly, so these keys ship inside the APK.
/// NOTE: these keys were previously committed to the backend repo and should
/// be rotated. For production, prefer --dart-define or a secrets pipeline.
///
/// Sources without keys: Reddit (via pullpush.io archive), Google Trends
/// (public RSS), Hacker News (Algolia API), Music (iTunes RSS/Search).
class ApiConfig {
  static const String youTubeKey = 'AIzaSyAf63RX80yCepWkqTCbOJqH9NwU3n_ttpg';
  static const String newsApiKey = 'b16b069ac1554fdaba3edbe8c632d002';
  static const String tmdbKey = 'a818eb1454383bdcb39576af4e8f54ab';
  static const String alphaVantageKey = '9F2ZXE5KLGDWTG7C';
  static const String coinMarketCapKey = '5bda27c4-51e9-413e-b07d-ec6a1bac07bc';

  static const String newsSources =
      'cnn,bbc-news,variety,espn,bleacher-report,bloomberg,'
      'techcrunch,wired,the-verge';
}
