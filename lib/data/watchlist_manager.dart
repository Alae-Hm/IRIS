import 'package:flutter/foundation.dart';

import '../models/movie.dart';

class WatchlistManager extends ChangeNotifier {
  static final WatchlistManager instance = WatchlistManager._internal();

  WatchlistManager._internal();

  final List<Movie> _movies = [];

  List<Movie> get movies => List.unmodifiable(_movies);

  bool contains(Movie movie) {
    return _movies.any((element) => element.id == movie.id);
  }

  void addMovie(Movie movie) {
    if (contains(movie)) return;

    _movies.add(movie);
    notifyListeners();
  }

  void removeMovie(Movie movie) {
    _movies.removeWhere((element) => element.id == movie.id);
    notifyListeners();
  }

  void toggleMovie(Movie movie) {
    if (contains(movie)) {
      removeMovie(movie);
    } else {
      addMovie(movie);
    }
  }

  void clearMovies() {
    if (_movies.isEmpty) return;

    _movies.clear();
    notifyListeners();
  }
}
