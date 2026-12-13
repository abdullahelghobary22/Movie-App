const _imageBase = 'https://image.tmdb.org/t/p';
const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December',
];

class Movie {
  final int id;
  final String title;
  final double rating;
  final int year;
  final String genres;
  final String overview;
  final String runtime;
  final String releaseDate;
  final String director;
  final String? posterUrl;
  final String? backdropUrl;

  const Movie({
    required this.id,
    required this.title,
    required this.rating,
    required this.year,
    required this.genres,
    required this.overview,
    this.runtime = '—',
    this.releaseDate = '—',
    this.director = '—',
    this.posterUrl,
    this.backdropUrl,
  });

  /// Item from /movie/popular, /movie/top_rated, /search/movie
  factory Movie.fromList(Map<String, dynamic> j, Map<int, String> genreNames) {
    final ids = (j['genre_ids'] as List? ?? []).cast<int>();
    return Movie(
      id: j['id'] as int,
      title: j['title'] ?? 'Untitled',
      rating: _rating(j['vote_average']),
      year: _year(j['release_date']),
      genres: ids.map((i) => genreNames[i]).whereType<String>().take(3).join(' · '),
      overview: _text(j['overview']),
      releaseDate: _date(j['release_date']),
      posterUrl: _img(j['poster_path'], 'w500'),
      backdropUrl: _img(j['backdrop_path'], 'w780'),
    );
  }

  /// Response of /movie/{id}?append_to_response=credits
  factory Movie.fromDetails(Map<String, dynamic> j) {
    final crew = (j['credits']?['crew'] as List? ?? []).cast<Map>();
    final director = crew.where((c) => c['job'] == 'Director').map((c) => c['name']).firstOrNull;
    final minutes = (j['runtime'] as num?)?.toInt() ?? 0;
    return Movie(
      id: j['id'] as int,
      title: j['title'] ?? 'Untitled',
      rating: _rating(j['vote_average']),
      year: _year(j['release_date']),
      genres: (j['genres'] as List? ?? []).map((g) => g['name']).take(3).join(' · '),
      overview: _text(j['overview']),
      runtime: minutes > 0 ? '${minutes ~/ 60}h ${minutes % 60}m' : '—',
      releaseDate: _date(j['release_date']),
      director: director?.toString() ?? '—',
      posterUrl: _img(j['poster_path'], 'w500'),
      backdropUrl: _img(j['backdrop_path'], 'w780'),
    );
  }
}

double _rating(Object? v) => (((v as num?)?.toDouble() ?? 0) * 10).round() / 10;

int _year(Object? d) {
  final s = d as String?;
  return (s == null || s.length < 4) ? 0 : int.tryParse(s.substring(0, 4)) ?? 0;
}

String _text(Object? v) {
  final s = (v as String?)?.trim() ?? '';
  return s.isEmpty ? 'No overview available.' : s;
}

String _date(Object? d) {
  final date = d is String ? DateTime.tryParse(d) : null;
  return date == null ? '—' : '${_months[date.month - 1]} ${date.day}, ${date.year}';
}

String? _img(Object? path, String size) => path == null ? null : '$_imageBase/$size$path';
