import '../models/movie.dart';
import '../models/recommendation.dart';
import '../models/user_preferences.dart';

class RecommendationEngine {
  static const double pointsPerCommonGenre = 10;
  static const double maxRatingBonus = 6;
  static const double pointsPerFavoriteGenre = 0.5;
  static const double maxFavoriteBonus = 3;

  const RecommendationEngine();

  Recommendation evaluate(
    Movie movie,
    UserPreferences prefs,
    List<Movie> catalog,
  ) {
    final liked = prefs.favoriteGenres;
    final common = movie.genres.where(liked.contains).toList();

    var score = common.length * pointsPerCommonGenre;
    final reasons = <String>[];

    if (common.isNotEmpty) {
      reasons.add('Recommandé parce que vous aimez ${_joinGenres(common)}');
    }

    var ratingBonus = 0.0;
    Movie? bestRated;
    var bestRatedBonus = 0.0;
    for (final other in catalog) {
      if (other.id == movie.id) continue;
      final rating = prefs.ratingOf(other.id);
      if (rating == null || rating < 4) continue;
      final shared = other.genres.where(movie.genres.contains).length;
      if (shared == 0) continue;
      final bonus = (rating - 3) * shared.toDouble();
      ratingBonus += bonus;
      if (bonus > bestRatedBonus) {
        bestRatedBonus = bonus;
        bestRated = other;
      }
    }
    if (ratingBonus > maxRatingBonus) ratingBonus = maxRatingBonus;
    if (bestRated != null) {
      reasons.add(
        'Proche de « ${bestRated.title} » '
        '(noté ${prefs.ratingOf(bestRated.id)}/5)',
      );
    }
    score += ratingBonus;

    var favoriteBonus = 0.0;
    Movie? bestFavorite;
    var bestFavoriteShared = 0;
    for (final other in catalog) {
      if (other.id == movie.id || !prefs.isFavorite(other.id)) continue;
      final shared = other.genres.where(movie.genres.contains).length;
      if (shared == 0) continue;
      favoriteBonus += shared * pointsPerFavoriteGenre;
      if (shared > bestFavoriteShared) {
        bestFavoriteShared = shared;
        bestFavorite = other;
      }
    }
    if (favoriteBonus > maxFavoriteBonus) favoriteBonus = maxFavoriteBonus;
    if (bestFavorite != null) {
      reasons.add('Similaire à votre favori « ${bestFavorite.title} »');
    }
    score += favoriteBonus;

    return Recommendation(
      movie: movie,
      score: score,
      commonGenres: common,
      reasons: reasons,
    );
  }

  List<Recommendation> recommend(UserPreferences prefs, List<Movie> catalog) {
    final result = [
      for (final movie in catalog) evaluate(movie, prefs, catalog),
    ];
    result.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      final byYear = b.movie.year.compareTo(a.movie.year);
      if (byYear != 0) return byYear;
      return a.movie.title.compareTo(b.movie.title);
    });
    return result;
  }

  String _joinGenres(List<String> genres) {
    if (genres.length == 1) return genres.first;
    final head = genres.sublist(0, genres.length - 1).join(', ');
    return '$head et ${genres.last}';
  }
}
