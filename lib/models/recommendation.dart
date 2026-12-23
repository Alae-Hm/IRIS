import 'movie.dart';

/// Résultat du calcul de recommandation pour un film :
/// score, raisons explicables et indicateur de correspondance réelle.
class Recommendation {
  final Movie movie;
  final double score;

  /// Genres communs entre le film et les genres préférés de l'utilisateur.
  final List<String> commonGenres;

  /// Phrases d'explication. Vide si aucune correspondance (pas d'explication
  /// trompeuse).
  final List<String> reasons;

  const Recommendation({
    required this.movie,
    required this.score,
    required this.commonGenres,
    required this.reasons,
  });

  /// Vrai si le film correspond réellement aux goûts de l'utilisateur.
  bool get hasMatch => reasons.isNotEmpty;

  /// Texte affiché sous le film dans l'écran « Pour vous ».
  String get explanation => hasMatch
      ? reasons.join(' · ')
      : 'Aucune correspondance avec vos goûts actuels.';
}
