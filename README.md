# Trendy

A Django web application that aggregates real-time trends, news, entertainment, and market data from multiple platforms into a single dashboard. Users can switch regions, search across sources, manage their profiles, and bookmark trending items.

## Features

- **Multi-Source Trend Aggregation**
  - **YouTube**: Most popular videos by region (YouTube Data API v3)
  - **Reddit**: Hot posts from `r/all`
  - **Google Trends**: Daily trending searches and interest-over-time queries (`pytrends`)
  - **Twitter / X**: Worldwide trending topics with tweet volume (via RapidAPI)
  - **Spotify**: New album releases filtered by market (`spotipy`)
  - **TMDb**: Popular movies and TV shows with posters and release dates
  - **NewsAPI**: Top headlines from CNN, BBC News, Variety, ESPN, Bloomberg, TechCrunch, Wired, The Verge, and more
- **Live Finance Data**
  - **Stocks**: Intraday stock quotes and price changes via **Alpha Vantage** (default: `AAPL`, `GOOGL`, `MSFT`)
  - **Crypto**: Latest cryptocurrency prices and 24h changes via **CoinMarketCap** (default: `BTC`, `ETH`, `ADA`)
  - **AJAX Endpoint**: Dynamically fetch updated stock and crypto data by custom symbols
- **Region Switching**: Session-based region selector (`US` default) that updates regional feeds like YouTube and Spotify
- **Unified Search**: Search across sources with both standard HTML and AJAX/JSON responses
- **User Accounts & Bookmarks**
  - Registration, login, profile viewing, and profile editing (including profile picture uploads)
  - Bookmark trending items and retrieve saved bookmarks via JSON endpoint

## Tech Stack

- **Backend**: Django 5.0.7 (Python)
- **Frontend**: HTML, CSS, JavaScript
- **Database**: SQLite (`db.sqlite3`)
- **APIs & Libraries**: `requests`, `spotipy`, `pytrends`, `newsapi`, `google-api-python-client`
- **Deployment**: Render (`render.yaml`)

## Setup & Installation

1. **Clone the repository**
   ```bash
   git clone [https://github.com/rootcreator/Trendy.git](https://github.com/rootcreator/Trendy.git)
   cd Trendy

```

2. **Create and activate a virtual environment**
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

```


3. **Install dependencies**
```bash
pip install -r requirements.txt

```


*(Note: Ensure `google-api-python-client` is also installed, as it is used for the YouTube Data API.)*
4. **Configure API keys**
Set the following keys in your environment or Django `settings.py`:
* `YOUTUBE_API_KEY`
* `SPOTIFY_CLIENT_ID`
* `SPOTIFY_CLIENT_SECRET`
* `TMDB_API_KEY`
* `NEWS_API_KEY`
* `TWITTER_API_KEY` (RapidAPI key for `twitter-api45.p.rapidapi.com`)
* `ALPHA_VANTAGE_API_KEY`
* `COINMARKETCAP_API_KEY`


5. **Run migrations and start the server**
```bash
python manage.py migrate
python manage.py runserver

```



## License

This project is open source and available for personal and educational use.

```
