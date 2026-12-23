import '../data/movie_catalog.dart';
import '../models/film_recommande.dart';

class ChatMoodService {
  List<FilmRecommande> recommander({
    required List<String> genresHumeur,
    required List<String> genresPreferes,
  }) {
    final List<FilmRecommande> resultats = [];

    if (genresHumeur.isEmpty) return resultats;

    for (final film in MovieCatalog.movies) {
      final genresCommuns = film.genres
          .where((genre) => genresHumeur.contains(genre))
          .toList();

      final preferencesCommunes = film.genres
          .where((genre) => genresPreferes.contains(genre))
          .toList();

      if (genresCommuns.isEmpty) continue;

      double score = 0;

      if (genresPreferes.isEmpty) {
        score = genresCommuns.length / genresHumeur.length * 100;
      } else {
        score =
            genresCommuns.length / genresHumeur.length * 70 +
            preferencesCommunes.length / genresPreferes.length * 30;
      }

      String explication = 'Adapté à ton envie de ${genresCommuns.join(", ")}.';

      if (preferencesCommunes.isNotEmpty) {
        explication +=
            ' Correspond aussi à tes genres préférés : '
            '${preferencesCommunes.join(", ")}.';
      }

      resultats.add(
        FilmRecommande(
          film: film,
          score: score.round(),
          explication: explication,
        ),
      );
    }

    resultats.sort((a, b) => b.score.compareTo(a.score));

    return resultats.take(3).toList();
  }

  List<String> detecterGenres(String message) {
    final texte = message.toLowerCase();

    if (texte.contains('horreur') ||
        texte.contains('peur') ||
        texte.contains('horror') ||
        texte.contains('scary') ||
        texte.contains('fear') ||
        texte.contains('رعب') ||
        texte.contains('مخيف')) {
      return ['Horreur', 'Thriller', 'Mystère'];
    }

    // Tristesse / Sadness / حزن
    if (texte.contains('triste') ||
        texte.contains('déprimé') ||
        texte.contains('réconfort') ||
        texte.contains('sad') ||
        texte.contains('depressed') ||
        texte.contains('comfort') ||
        texte.contains('حزين') ||
        texte.contains('حزن') ||
        texte.contains('كئيب')) {
      return ['Comédie', 'Animation', 'Famille'];
    }

    // Stress / Fatigue / Tired / تعب
    if (texte.contains('stress') ||
        texte.contains('fatigué') ||
        texte.contains('calme') ||
        texte.contains('tired') ||
        texte.contains('chill') ||
        texte.contains('relax') ||
        texte.contains('تعب') ||
        texte.contains('مرهق') ||
        texte.contains('قلق') ||
        texte.contains('استرخاء')) {
      return ['Animation', 'Famille', 'Comédie'];
    }

    // Amour / Romance / Love / حب
    if (texte.contains('amour') ||
        texte.contains('romantique') ||
        texte.contains('love') ||
        texte.contains('romantic') ||
        texte.contains('حب') ||
        texte.contains('رومانسي')) {
      return ['Romance', 'Drame'];
    }

    // Action / Adrenaline / أكشن
    if (texte.contains('adrénaline') ||
        texte.contains('action') ||
        texte.contains('fight') ||
        texte.contains('thrill') ||
        texte.contains('حماس') ||
        texte.contains('أكشن') ||
        texte.contains('اكشن') ||
        texte.contains('مغامرة')) {
      return ['Action', 'Aventure', 'Thriller'];
    }

    if (texte.contains('rire') ||
        texte.contains('heureux') ||
        texte.contains('funny') ||
        texte.contains('happy') ||
        texte.contains('laugh') ||
        texte.contains('joy') ||
        texte.contains('ضحك') ||
        texte.contains('كوميديا') ||
        texte.contains('فرح') ||
        texte.contains('سعيد')) {
      return ['Comédie', 'Animation'];
    }

    if (texte.contains('espace') ||
        texte.contains('futur') ||
        texte.contains('space') ||
        texte.contains('sci-fi') ||
        texte.contains('scifi') ||
        texte.contains('فضاء') ||
        texte.contains('خيال علمي')) {
      return ['Science-fiction', 'Aventure'];
    }

    return MovieCatalog.allGenres
        .where((genre) => texte.contains(genre.toLowerCase()))
        .toList();
  }
}
