import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:moviemind/data/movie_catalog.dart';
import 'package:moviemind/data/movie_filters.dart';
import 'package:moviemind/data/recommendation_engine.dart';
import 'package:moviemind/models/movie.dart';
import 'package:moviemind/models/user_preferences.dart';

void main() {
  const engine = RecommendationEngine();
  final movies = MovieCatalog.movies;

  UserPreferences prefsWith(Set<String> genres) {
    final prefs = UserPreferences()..setFavoriteGenres(genres);
    return prefs;
  }

  group('Catalogue local', () {
    test('contient au moins 15 films aux identifiants uniques', () {
      expect(movies.length, greaterThanOrEqualTo(15));
      expect(movies.map((m) => m.id).toSet().length, movies.length);
    });

    test('inclut le documentaire parmi les genres disponibles', () {
      expect(MovieCatalog.allGenres, contains(MovieCatalog.documentary));
      expect(
        movies.where(
          (movie) => movie.genres.contains(MovieCatalog.documentary),
        ),
        hasLength(1),
      );
    });

    test('chaque film a des genres et une affiche existante', () {
      for (final m in movies) {
        expect(m.genres, isNotEmpty);
        expect(File(m.posterAsset).existsSync(), isTrue, reason: m.posterAsset);
      }
    });

    test('chaque film a une galerie locale avec des images existantes', () {
      for (final movie in movies) {
        expect(movie.galleryAssets, isNotEmpty, reason: movie.id);
        for (final asset in movie.galleryAssets) {
          expect(File(asset).existsSync(), isTrue, reason: asset);
        }
      }
    });

    test('fromMap / toMap sont cohérents', () {
      for (final movie in movies) {
        final copy = Movie.fromMap(movie.toMap());
        expect(copy.title, movie.title);
        expect(copy.tagline, movie.tagline);
        expect(
          copy.cast.map((member) => (member.actor, member.role)).toList(),
          movie.cast.map((member) => (member.actor, member.role)).toList(),
        );
      }
    });

    test('les acteurs et leurs rôles sont renseignés', () {
      for (final movie in movies) {
        expect(movie.tagline?.trim().isNotEmpty, isTrue, reason: movie.id);
        expect(movie.cast, isNotEmpty, reason: movie.id);
        for (final member in movie.cast) {
          expect(member.actor.trim(), isNotEmpty, reason: movie.id);
          expect(member.role.trim(), isNotEmpty, reason: movie.id);
        }
      }
    });
  });

  group('Score simple (genres + notes)', () {
    test('SF + Aventure bat une comédie sans genre commun', () {
      final prefs = prefsWith({
        MovieCatalog.scienceFiction,
        MovieCatalog.adventure,
        MovieCatalog.thriller,
      });
      final sfAdventure = movies
          .map((movie) => engine.evaluate(movie, prefs, movies))
          .firstWhere(
            (recommendation) => recommendation.commonGenres.isNotEmpty,
          );
      final noMatch = movies
          .map((movie) => engine.evaluate(movie, prefs, movies))
          .firstWhere((recommendation) => !recommendation.hasMatch);
      expect(sfAdventure.score, greaterThan(noMatch.score));
      expect(noMatch.score, 0);
    });

    test('une note élevée sur un film similaire ajoute un bonus', () {
      final prefs = prefsWith({
        MovieCatalog.scienceFiction,
        MovieCatalog.adventure,
        MovieCatalog.thriller,
      });
      expect(engine.evaluate(movies[14], prefs, movies).score, 10);
      prefs.rate('m17', 5);
      final rec = engine.evaluate(movies[14], prefs, movies);
      expect(rec.score, 12);
      expect(rec.explanation, contains('Spider-Man'));
    });

    test('un favori similaire ajoute un petit bonus', () {
      final prefs = prefsWith({
        MovieCatalog.scienceFiction,
        MovieCatalog.adventure,
        MovieCatalog.thriller,
      });
      prefs.toggleFavorite('m17');
      expect(engine.evaluate(movies[14], prefs, movies).score, 10.5);
    });
  });

  group('Tests de validation du mini-projet', () {
    test('changer les genres préférés modifie l\'ordre proposé', () {
      final prefs = prefsWith({
        MovieCatalog.scienceFiction,
        MovieCatalog.adventure,
        MovieCatalog.thriller,
      });
      final before = engine.recommend(prefs, movies).map((r) => r.movie.id);
      prefs.setFavoriteGenres({
        MovieCatalog.romance,
        MovieCatalog.drama,
        MovieCatalog.comedy,
      });
      final after = engine.recommend(prefs, movies).map((r) => r.movie.id);
      expect(after.toList(), isNot(before.toList()));
      expect(after.first, isNot(before.first));
    });

    test('un favori reste sélectionné et sans doublon', () {
      final prefs = UserPreferences();
      prefs.toggleFavorite('m01');
      expect(prefs.isFavorite('m01'), isTrue);
      expect(prefs.favoritesCount, 1);
      prefs.toggleFavorite('m02');
      expect(prefs.favoritesCount, 2);
      prefs.toggleFavorite('m01');
      expect(prefs.isFavorite('m01'), isFalse);
      expect(prefs.favoritesCount, 1);
    });

    test('un film sans correspondance n\'a pas d\'explication trompeuse', () {
      final prefs = prefsWith({
        MovieCatalog.scienceFiction,
        MovieCatalog.adventure,
        MovieCatalog.thriller,
      });
      final noMatch = movies.firstWhere(
        (movie) => movie.genres.every(
          (genre) => !prefs.favoriteGenres.contains(genre),
        ),
      );
      final rec = engine.evaluate(noMatch, prefs, movies);
      expect(rec.hasMatch, isFalse);
      expect(rec.reasons, isEmpty);
      expect(rec.explanation, isNot(contains('Recommandé parce que')));
    });

    test('la recherche ne casse pas les recommandations', () {
      final prefs = prefsWith({
        MovieCatalog.scienceFiction,
        MovieCatalog.adventure,
        MovieCatalog.thriller,
      });
      final before = engine.recommend(prefs, movies).map((r) => r.movie.id);
      final found = filterMovies(movies, query: 'zzz-inconnu');
      expect(found, isEmpty);
      final after = engine.recommend(prefs, movies).map((r) => r.movie.id);
      expect(after.toList(), before.toList());
      expect(after.length, movies.length);
    });
  });

  group('Recherche, filtres et tri', () {
    test('la recherche ignore accents et majuscules', () {
      expect(normalizeText('ÉTOILE'), normalizeText('etoile'));
      expect(filterMovies(movies, query: 'DIE HARD').map((m) => m.id), ['m15']);
    });

    test('filtre de durée et d\'année', () {
      final short = filterMovies(movies, duration: DurationFilter.short);
      expect(short.every((m) => m.durationMinutes < 100), isTrue);
      final old = filterMovies(movies, year: YearFilter.before2000);
      expect(old.every((m) => m.year < 2000), isTrue);
    });

    test('filtre par genre et tri par année décroissante', () {
      final sf = filterMovies(
        movies,
        genre: MovieCatalog.scienceFiction,
        sort: SortOption.yearDesc,
      );
      expect(sf.every((m) => m.genres.contains('Science-fiction')), isTrue);
      for (var i = 1; i < sf.length; i++) {
        expect(sf[i - 1].year >= sf[i].year, isTrue);
      }
    });
  });

  group('UserPreferences', () {
    test('refuse un nombre de genres différent de 3', () {
      final prefs = UserPreferences()..setFavoriteGenres({'Drame'});
      expect(prefs.hasGenres, isFalse);
    });

    test('modifier une note notifie les écouteurs', () {
      final prefs = UserPreferences();
      var calls = 0;
      prefs.addListener(() => calls++);
      prefs.rate('m01', 3);
      prefs.rate('m01', 5);
      expect(prefs.ratingOf('m01'), 5);
      expect(calls, 2);
      prefs.clearRating('m01');
      expect(prefs.ratingOf('m01'), isNull);
    });
  });
}
