import 'package:dio/dio.dart';

import '../models/movie.dart';

/// Error with a message that is safe to show to the user.
class AppException implements Exception {
  final String message;
  const AppException(this.message);
}

/// Talks to TMDB and keeps favorites in memory.
class MovieService {
  // Run with: flutter run --dart-define=TMDB_API_KEY=your_key
  static const _apiKey = String.fromEnvironment('TMDB_API_KEY');
  static const _base = 'https://api.themoviedb.org/3';

  final _dio = Dio(BaseOptions(
    baseUrl: _base,
    queryParameters: {'api_key': _apiKey, 'language': 'en-US'},
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));
  Map<int, String>? _genres;

  // ---------- API ----------
  Future<List<Movie>> popular() => _list('/movie/popular');
  Future<List<Movie>> topRated() => _list('/movie/top_rated');
  Future<List<Movie>> search(String query) =>
      _list('/search/movie', {'query': query, 'include_adult': 'false'});

  Future<Movie> details(int id) async {
    final json = await _get('/movie/$id', {'append_to_response': 'credits'});
    return Movie.fromDetails(json);
  }

  Future<List<Movie>> _list(String path, [Map<String, String> query = const {}]) async {
    final genres = await _loadGenres();
    final json = await _get(path, query);
    return (json['results'] as List).map((e) => Movie.fromList(e, genres)).toList();
  }

  Future<Map<int, String>> _loadGenres() async {
    if (_genres != null) return _genres!;
    final json = await _get('/genre/movie/list');
    return _genres = {for (final g in json['genres'] as List) g['id'] as int: g['name'] as String};
  }

  Future<Map<String, dynamic>> _get(String path, [Map<String, String> query = const {}]) async {
    if (_apiKey.isEmpty) {
      throw const AppException(
          'TMDB API key is missing. Run with --dart-define=TMDB_API_KEY=your_key');
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>(path, queryParameters: query);
      return res.data!;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401) throw const AppException('Invalid TMDB API key.');
      if (code != null) throw AppException('Server error ($code).');
      throw const AppException('Could not reach the server. Check your internet connection.');
    }
  }

  // ---------- Favorites (kept in memory only) ----------
  final List<Movie> _favorites = [];

  Future<List<Movie>> favorites() async => List.of(_favorites);

  Future<void> toggleFavorite(Movie movie) async {
    final i = _favorites.indexWhere((m) => m.id == movie.id);
    i >= 0 ? _favorites.removeAt(i) : _favorites.insert(0, movie);
  }
}