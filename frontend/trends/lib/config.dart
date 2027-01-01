/// API keys and endpoints. This app is fully standalone — it calls the
/// third-party APIs directly, so these keys ship inside the APK.
/// Rotate the keys that were previously committed to the backend repo.
class ApiConfig {
  static const String youTubeKey = 'YOUR_YOUTUBE_API_KEY';
  static const String spotifyId = 'YOUR_SPOTIFY_CLIENT_ID';
  static const String spotifySecret = 'YOUR_SPOTIFY_CLIENT_SECRET';
  static const String newsApiKey = 'YOUR_NEWS_API_KEY';
  static const String twitterRapidApiKey = 'YOUR_RAPIDAPI_KEY';
  static const String tmdbKey = 'YOUR_TMDB_API_KEY';
  static const String alphaVantageKey = 'YOUR_ALPHA_VANTAGE_API_KEY';
  static const String coinMarketCapKey = 'YOUR_COINMARKETCAP_API_KEY';

  static const String newsSources =
      'cnn,bbc-news,variety,espn,bleacher-report,bloomberg,'
      'techcrunch,wired,the-verge';
}
