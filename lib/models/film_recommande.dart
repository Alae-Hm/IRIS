import 'movie.dart';

class FilmRecommande {
  final Movie film;
  final int score;
  final String explication;

  const FilmRecommande({
    required this.film,
    required this.score,
    required this.explication,
  });
}
