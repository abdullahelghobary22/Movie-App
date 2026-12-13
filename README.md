# CineScope
CineScope is a Flutter mobile app for discovering movies. Users browse a featured film and popular and top-rated lists, search for any title, open a details page, and save favorites, all in a dark, mobile-first UI. Movie data and images come from the TMDB API.

Features

* Splash screen: branded intro that leads into the app.
* Home: featured movie, horizontally scrolling "Popular movies" and "Top rated" lists, a search shortcut, and pull-to-refresh.
* Search: live search with debounce, loading, empty ("No movies found"), and error states with a retry button.
* Movie details: backdrop, poster, rating, genres, overview, runtime, release date, and director.
* Favorites: add or remove movies with a heart button, with an empty state when nothing is saved.
* Profile: a simple profile screen showing the saved favorites count and app info.
* Error handling: friendly messages for a missing or invalid API key, no connection, and server errors.

Tech Stack

* Framework: Flutter (Dart SDK ^3.13.7)
* State management: flutter_bloc (Cubit)
* Networking: Dio, calling the TMDB REST API
* UI: Material 3 dark theme, network images with placeholders
* Data source: [TMDB](https://www.themoviedb.org/) (The Movie Database)

Architecture
The project is organized by responsibility, with simple, readable files:

```
lib/
  main.dart          # App entry point and Cubit providers
  theme.dart         # Colors and dark theme
  models/            # Movie model and JSON parsing
  services/          # MovieService: TMDB API calls and favorites
  cubits/            # Home, Search and Favorites cubits and states
  screens/           # Splash, main (tabs), home, search, favorites, details, profile
  widgets/           # Reusable widgets: MovieCard, MovieGrid, MessageView
```

* Screens read state from Cubits through `BlocBuilder`.
* Cubits call `MovieService` and emit states (`initial`, `loading`, `success`, `error`).
* `MovieService` talks to TMDB with Dio and turns failures into readable `AppException` messages.

Getting Started
Prerequisites

* Flutter SDK (Dart ^3.13.7)
* A free TMDB API key (v3 "API Key") from https://www.themoviedb.org/settings/api

Setup

```
flutter pub get
flutter run --dart-define=TMDB_API_KEY=YOUR_API_KEY
```

To run from VS Code, create `.vscode/launch.json` and pass the key through `args`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "movie_app",
      "request": "launch",
      "type": "dart",
      "args": ["--dart-define=TMDB_API_KEY=YOUR_API_KEY"]
    }
  ]
}
```

Notes

* Never commit your API key. `.vscode/` is listed in `.gitignore` for this reason.
* Favorites are kept in memory, so they reset when the app is closed.
* Android release builds need the internet permission in `android/app/src/main/AndroidManifest.xml`:
  `<uses-permission android:name="android.permission.INTERNET"/>`
* This product uses the TMDB API but is not endorsed or certified by TMDB.
