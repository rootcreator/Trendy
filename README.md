# Trendy

A trend-aggregator app: a Django web dashboard plus a standalone Flutter Android app. Both pull live data from multiple platforms (YouTube, Reddit, Google Trends, Twitter/X, Spotify, TMDb, NewsAPI, Alpha Vantage stocks, CoinMarketCap crypto) — the Flutter app calls these APIs directly and does not depend on the Django backend.

## Repository layout

- `backend/` — Django 5.0.7 web app (dashboard, auth, bookmarks, region switching)
- `frontend/trends/` — Flutter Android app (standalone)

## Backend

### Features

- **Multi-source trend aggregation** — YouTube (Data API v3), Reddit, Google Trends (`pytrends`), Twitter/X trends (RapidAPI), Spotify new releases, TMDb movies/TV, NewsAPI headlines
- **Live finance data** — Alpha Vantage intraday stock quotes, CoinMarketCap crypto prices, AJAX refresh endpoint
- **Region switching** — session-based region selector (`US` default)
- **Unified search** — across sources with HTML and AJAX/JSON responses
- **User accounts & bookmarks** — registration, login, profile editing with photo upload, trend bookmarks
- **Server-side caching** — external API responses cached via Django's cache framework (5–60 min TTLs depending on source)

### Tech stack

- Django 5.0.7, SQLite, `requests`, `spotipy`, `pytrends`, `newsapi-python`, `google-api-python-client`, `djangorestframework`, `whitenoise`, `python-dotenv`
- Deployment: Render (`backend/render.yaml`)

### Setup

```bash
cd backend
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env            # fill in API keys
python manage.py migrate
python manage.py runserver
```

### Configuration

All secrets and host settings come from environment variables / `backend/.env` (see `.env.example`):

- `DJANGO_SECRET_KEY`, `DJANGO_DEBUG`, `DJANGO_ALLOWED_HOSTS`, `DJANGO_CSRF_TRUSTED_ORIGINS`
- `YOUTUBE_API_KEY`, `SPOTIFY_CLIENT_ID`, `SPOTIFY_CLIENT_SECRET`, `NEWS_API_KEY`, `TWITTER_API_KEY`, `TMDB_API_KEY`, `ALPHA_VANTAGE_API_KEY`, `COINMARKETCAP_API_KEY`

> **Note:** API keys that were previously committed to the repo should be rotated — they remain in git history.

## Frontend

Flutter Android app in `frontend/trends/`. Standalone: it calls the third-party trend/finance APIs directly, so the API keys ship inside the app (acceptable for personal use; restrict keys by app signature where the provider supports it).

```bash
cd frontend/trends
flutter pub get
flutter run
```

## License

Open source, for personal and educational use.
