import 'package:flutter/foundation.dart';

/// Préférences de l'utilisateur : genres favoris, notes personnelles et
/// favoris. C'est la source de vérité unique de l'application (séance 8) :
/// un `ChangeNotifier` fourni par `ChangeNotifierProvider` (séance 8/9).
class UserPreferences extends ChangeNotifier {
  /// Nombre de genres que l'utilisateur doit choisir.
  static const int requiredGenreCount = 3;

  final Set<String> _favoriteGenres = {};
  final Map<String, int> _ratings = {};
  // Set => aucun doublon possible dans les favoris.
  final Set<String> _favoriteIds = {};
  final Set<String> _watchedIds = {};

  // ---- Lecture (vues non modifiables : on ne mute jamais depuis l'UI) ----
  Set<String> get favoriteGenres => Set.unmodifiable(_favoriteGenres);
  Map<String, int> get ratings => Map.unmodifiable(_ratings);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  bool get hasGenres => _favoriteGenres.length == requiredGenreCount;
  int get favoritesCount => _favoriteIds.length;
  int get ratingsCount => _ratings.length;

  bool isFavorite(String movieId) => _favoriteIds.contains(movieId);
  bool isWatched(String movieId) => _watchedIds.contains(movieId);

  /// Note personnelle (1 à 5) ou null si le film n'est pas noté.
  int? ratingOf(String movieId) => _ratings[movieId];

  // ---- Actions métier ----

  /// Remplace les genres préférés (ignore les sélections invalides).
  void setFavoriteGenres(Set<String> genres) {
    if (genres.length != requiredGenreCount) return;
    _favoriteGenres
      ..clear()
      ..addAll(genres);
    notifyListeners();
  }

  /// Ajoute le film aux favoris s'il est absent, sinon le retire.
  void toggleFavorite(String movieId) {
    if (!_favoriteIds.add(movieId)) {
      _favoriteIds.remove(movieId);
    }
    notifyListeners();
  }

  /// Marque un film comme vu ou retire cette marque.
  void toggleWatched(String movieId) {
    if (!_watchedIds.add(movieId)) {
      _watchedIds.remove(movieId);
    }
    notifyListeners();
  }

  /// Attribue ou modifie la note (1 à 5). Une note identique ne notifie pas.
  void rate(String movieId, int rating) {
    if (rating < 1 || rating > 5) return;
    if (_ratings[movieId] == rating) return;
    _ratings[movieId] = rating;
    notifyListeners();
  }

  /// Supprime la note d'un film.
  void clearRating(String movieId) {
    if (_ratings.remove(movieId) != null) {
      notifyListeners();
    }
  }
}
