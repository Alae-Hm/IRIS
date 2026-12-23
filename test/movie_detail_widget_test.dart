import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviemind/data/movie_catalog.dart';
import 'package:moviemind/data/recommendation_engine.dart';
import 'package:moviemind/models/movie.dart';
import 'package:moviemind/models/user_preferences.dart';
import 'package:moviemind/screens/movie_detail_screen.dart';
import 'package:moviemind/widgets/movie_gallery.dart';
import 'package:moviemind/widgets/poster_image.dart';
import 'package:provider/provider.dart';

const film = Movie(
  id: 'test-film-001',
  title: 'Film de test',
  tagline: 'Une accroche cinématographique.',
  genres: ['Drame', 'Thriller'],
  year: 2021,
  durationMinutes: 121,
  imdbRating: 7.5,
  language: 'Français',
  synopsis: 'Synopsis vérifié pour le test.',
  posterAsset: 'assets/images/m01.png',
  cast: [
    CastMember(actor: 'Actrice principale', role: 'Héroïne'),
    CastMember(actor: 'Acteur secondaire', role: 'Ami'),
  ],
  screenwriter: 'Nom du scénariste',
  director: 'Nom du réalisateur',
  producer: 'Producteur du test',
  cinematographer: 'Directrice photo du test',
  originCountry: 'France',
  productionCompany: 'Studio',
  galleryAssets: ['assets/images/m02.png', 'assets/images/m03.png'],
  parentalGuide: ParentalGuide(
    rating: '12',
    summary: 'Résumé du guide parental.',
    categories: [
      ParentalGuideCategory(
        name: 'Violence',
        severity: 'Modérée',
        details: ['Quelques scènes de violence.'],
      ),
    ],
  ),
  awards: ['Prix du public (2022)'],
);

Widget detailApp(Movie movie, {Set<String> genres = const <String>{}}) {
  return MultiProvider(
    providers: [
      Provider<MovieCatalog>(create: (_) => const MovieCatalog()),
      Provider<RecommendationEngine>(
        create: (_) => const RecommendationEngine(),
      ),
      ChangeNotifierProvider<UserPreferences>(
        create: (_) {
          final preferences = UserPreferences();
          if (genres.length == UserPreferences.requiredGenreCount) {
            preferences.setFavoriteGenres(genres);
          }
          return preferences;
        },
      ),
    ],
    child: MaterialApp(home: MovieDetailScreen(movie: movie)),
  );
}

void main() {
  testWidgets('affiche les métadonnées fournies sans faux contenu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(detailApp(film));
    await tester.pumpAndSettle();

    expect(find.text('Film de test'), findsOneWidget);
    expect(find.text('Une accroche cinématographique.'), findsOneWidget);
    expect(find.text('2021'), findsOneWidget);
    expect(find.text('7.5 IMDb'), findsOneWidget);
    expect(find.text('2 h 01'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('12'), findsNWidgets(2));
    expect(find.text('Bande-annonce · démo'), findsNothing);
    expect(find.text('IMDb · démo'), findsNothing);
    expect(find.byType(PosterImage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('les actions du hero sont distinctes sans boutons de saut', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(detailApp(film));
    await tester.pumpAndSettle();

    expect(find.text('Explorer le film'), findsNothing);
    expect(find.text('Voir la bande-annonce'), findsNothing);
    final favorite = tester.getRect(find.byTooltip('Ajouter aux favoris'));
    final watched = tester.getRect(
      find.widgetWithText(OutlinedButton, 'À voir'),
    );
    expect(favorite.overlaps(watched), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('les actions utilisateur restent actives', (tester) async {
    await tester.pumpWidget(detailApp(film));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('À voir'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);

    final watchedButton = find.widgetWithText(OutlinedButton, 'À voir');
    await tester.tap(watchedButton);
    await tester.pumpAndSettle();

    expect(find.text('Vu'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byTooltip('Noter 4/5'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Noter 4/5'));
    await tester.pumpAndSettle();
    expect(find.text('Votre note : 4/5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('affiche guide, casting, crédits et récompenses renseignés', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(detailApp(film));
    await tester.pumpAndSettle();

    expect(find.text('Synopsis'), findsOneWidget);
    expect(find.text('Casting'), findsOneWidget);
    expect(find.text('Actrice principale'), findsOneWidget);
    expect(find.text('Héroïne'), findsOneWidget);
    expect(find.text('Nom du scénariste'), findsOneWidget);
    expect(find.text('Nom du réalisateur'), findsOneWidget);
    expect(find.text('Producteur du test'), findsOneWidget);
    expect(find.text('Directrice photo du test'), findsOneWidget);
    expect(find.text('Guide parental'), findsOneWidget);
    expect(find.text('12'), findsNWidgets(2));
    final severityDot = tester.widget<Container>(
      find.byKey(const ValueKey('parental-category-severity-Violence')),
    );
    expect(
      (severityDot.decoration! as BoxDecoration).color,
      const Color(0xFFE8B64C),
    );
    expect(find.text('Prix du public (2022)'), findsOneWidget);
    expect(find.text('· démo'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('affiche des recommandations liées aux genres choisis', (
    tester,
  ) async {
    const selectedGenres = {
      MovieCatalog.drama,
      MovieCatalog.adventure,
      MovieCatalog.scienceFiction,
    };
    final preferences = UserPreferences()..setFavoriteGenres(selectedGenres);
    final expected = const RecommendationEngine()
        .recommend(preferences, const MovieCatalog().all)
        .where(
          (recommendation) =>
              recommendation.movie.id != film.id &&
              recommendation.commonGenres.isNotEmpty,
        )
        .first;

    await tester.pumpWidget(detailApp(film, genres: selectedGenres));
    await tester.pumpAndSettle();

    expect(find.text('À voir'), findsOneWidget);
    expect(find.byTooltip('Ajouter aux favoris'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('À découvrir ensuite'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('À découvrir ensuite'), findsOneWidget);
    expect(
      find.byKey(ValueKey('detail-recommendation-${expected.movie.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('detail-recommendation-${film.id}')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('la galerie ouvre les images en plein écran', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(detailApp(film));
    await tester.pumpAndSettle();

    final galleryFinder = find.byType(MovieGallery);
    await tester.ensureVisible(galleryFinder);
    await tester.pumpAndSettle();
    expect(galleryFinder, findsOneWidget);
    expect(find.byTooltip('Faire défiler vers la gauche'), findsOneWidget);
    expect(find.byTooltip('Faire défiler vers la droite'), findsOneWidget);

    final galleryThumbnail = find.descendant(
      of: galleryFinder,
      matching: find.byKey(const ValueKey('movie-gallery-thumbnail-0')),
    );
    expect(tester.widget<InkWell>(galleryThumbnail.first).onTap, isNotNull);
    await tester.tap(galleryThumbnail.first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Fermer la galerie'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-900, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Fermer la galerie'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsNothing);
  });

  testWidgets('masque les sections optionnelles non renseignées', (
    tester,
  ) async {
    const filmWithoutExtras = Movie(
      id: 'film-minimal',
      title: 'Fiche minimale',
      genres: [],
      year: 0,
      durationMinutes: 0,
      synopsis: '',
      posterAsset: 'assets/images/m01.png',
    );

    await tester.pumpWidget(detailApp(filmWithoutExtras));
    await tester.pumpAndSettle();

    expect(find.text('IMDb'), findsNothing);
    expect(find.text('Synopsis'), findsNothing);
    expect(find.text('Casting'), findsNothing);
    expect(find.text('Galerie photos'), findsNothing);
    expect(find.text('Guide parental'), findsNothing);
    expect(find.text('Récompenses'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('Movie map preserves the real detail fields', () {
    final decoded = Movie.fromMap(film.toMap());
    expect(
      decoded.cast.map((member) => member.actor).toList(),
      film.cast.map((member) => member.actor).toList(),
    );
    expect(decoded.cast.first.role, 'Héroïne');
    expect(decoded.producer, film.producer);
    expect(decoded.cinematographer, film.cinematographer);
    expect(decoded.trailerAsset, film.trailerAsset);
    expect(decoded.galleryAssets, film.galleryAssets);
    expect(decoded.parentalGuide?.categories.single.name, 'Violence');
    expect(decoded.awards, film.awards);
  });

  test('Movie map accepts legacy string casting and incomplete cast roles', () {
    final decoded = Movie.fromMap({
      'id': 'legacy-cast-film',
      'title': 'Ancienne fiche',
      'genres': <String>[],
      'year': 2000,
      'durationMinutes': 90,
      'synopsis': 'Résumé',
      'posterAsset': 'assets/images/m01.png',
      'cast': [
        'Ancien acteur',
        {'actor': 'Actrice', 'role': 'Personnage'},
        {'actor': 'Rôle inconnu'},
      ],
    });

    expect(decoded.cast.map((member) => member.actor).toList(), [
      'Ancien acteur',
      'Actrice',
      'Rôle inconnu',
    ]);
    expect(decoded.cast.map((member) => member.role).toList(), [
      '',
      'Personnage',
      '',
    ]);
  });
}
