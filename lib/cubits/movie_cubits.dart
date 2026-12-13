import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/movie.dart';
import '../services/movie_service.dart';

enum Status { initial, loading, success, error }

String _message(Object e) => e is AppException ? e.message : 'Something went wrong. Please try again.';

// ======================= Home =======================
class HomeState {
  final Status status;
  final Movie? featured;
  final List<Movie> popular;
  final List<Movie> topRated;
  final String error;

  const HomeState({
    this.status = Status.loading,
    this.featured,
    this.popular = const [],
    this.topRated = const [],
    this.error = '',
  });
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._service) : super(const HomeState());
  final MovieService _service;

  Future<void> load() async {
    emit(const HomeState());
    try {
      final r = await Future.wait([_service.popular(), _service.topRated()]);
      final featured = r[0].firstWhere((m) => m.backdropUrl != null, orElse: () => r[0].first);
      emit(HomeState(status: Status.success, featured: featured, popular: r[0], topRated: r[1]));
    } catch (e) {
      emit(HomeState(status: Status.error, error: _message(e)));
    }
  }
}

// ======================= Search =======================
class SearchState {
  final Status status; // initial = nothing typed yet
  final List<Movie> results;
  final String error;
  const SearchState({this.status = Status.initial, this.results = const [], this.error = ''});
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._service) : super(const SearchState());
  final MovieService _service;
  Timer? _debounce;
  String _query = '';

  void onChanged(String text) {
    _query = text.trim();
    _debounce?.cancel();
    if (_query.isEmpty) return emit(const SearchState());
    emit(const SearchState(status: Status.loading));
    _debounce = Timer(const Duration(milliseconds: 400), _run);
  }

  void retry() => onChanged(_query);

  Future<void> _run() async {
    final q = _query;
    try {
      final results = await _service.search(q);
      if (q == _query) emit(SearchState(status: Status.success, results: results));
    } catch (e) {
      if (q == _query) emit(SearchState(status: Status.error, error: _message(e)));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}

// ======================= Favorites =======================
class FavoritesCubit extends Cubit<List<Movie>> {
  FavoritesCubit(this._service) : super(const []);
  final MovieService _service;

  bool isFavorite(int id) => state.any((m) => m.id == id);

  Future<void> load() async => emit(await _service.favorites());

  Future<void> toggle(Movie movie) async {
    await _service.toggleFavorite(movie);
    await load();
  }
}
