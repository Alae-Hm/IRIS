import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviemind/app_theme.dart';
import 'package:moviemind/data/movie_catalog.dart';
import 'package:moviemind/data/recommendation_engine.dart';
import 'package:moviemind/models/movie.dart';
import 'package:moviemind/models/user_preferences.dart';
import 'package:moviemind/providers/chat_mood_provider.dart';
import 'package:moviemind/screens/catalog_screen.dart';
import 'package:moviemind/screens/favorites_screen.dart';
import 'package:moviemind/screens/for_you_screen.dart';
import 'package:moviemind/screens/home_screen.dart';
import 'package:moviemind/screens/main_screen.dart';
import 'package:moviemind/screens/movie_detail_screen.dart';
import 'package:moviemind/screens/preferences_screen.dart';
import 'package:moviemind/screens/watchlist_screen.dart';
import 'package:moviemind/widgets/movie_list_tile.dart';
import 'package:provider/provider.dart';

const _genres = {'Science-fiction', 'Aventure', 'Thriller'};

Widget _app(
  Widget home,
  UserPreferences preferences, {
  ChatMoodProvider? chatProvider,
}) {
  return MultiProvider(
    providers: [
      Provider<MovieCatalog>(create: (_) => const MovieCatalog()),
      Provider<RecommendationEngine>(
        create: (_) => const RecommendationEngine(),
      ),
      ChangeNotifierProvider<UserPreferences>.value(value: preferences),
      if (chatProvider == null)
        ChangeNotifierProvider<ChatMoodProvider>(
          create: (_) => ChatMoodProvider(forcerModeLocal: true),
        )
      else
        ChangeNotifierProvider<ChatMoodProvider>.value(value: chatProvider),
    ],
    child: MaterialApp(theme: buildMovieMindTheme(), home: home),
  );
}

List<Movie> _featuredMoviesFor(Set<String> genres) {
  final movies = const MovieCatalog().all
      .where((movie) => movie.genres.any(genres.contains))
      .toList();
  movies.sort((a, b) {
    final aMatches = a.genres.where(genres.contains).length;
    final bMatches = b.genres.where(genres.contains).length;
    final byGenreMatch = bMatches.compareTo(aMatches);
    if (byGenreMatch != 0) return byGenreMatch;

    final byRating = (b.imdbRating ?? 0).compareTo(a.imdbRating ?? 0);
    if (byRating != 0) return byRating;
    return b.year.compareTo(a.year);
  });
  return movies.take(5).toList();
}

void main() {
  testWidgets('l’accueil masque Pour vous et ouvre la liste à regarder', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    await tester.pumpWidget(_app(HomeScreen(onOpenTab: (_) {}), preferences));
    await tester.pumpAndSettle();

    expect(find.text('Pour vous'), findsNothing);
    expect(find.text('Films récents'), findsOneWidget);
    await tester.tap(find.byTooltip('Ouvrir la liste à regarder plus tard'));
    await tester.pumpAndSettle();

    expect(find.byType(WatchlistScreen), findsOneWidget);
    expect(find.text('À regarder plus tard'), findsOneWidget);
  });

  testWidgets('la navigation reste en bas sur mobile et grand écran', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(_app(const MainScreen(), preferences));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
      hasLength(4),
    );
    expect(tester.getSize(find.byType(NavigationBar)).height, 72);
    expect(find.byKey(const ValueKey('featured-carousel')), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(320, 720);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(FavoritesScreen), findsOneWidget);
    expect(find.text('Moi'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ChatMood est accessible à droite de la navigation du bas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);
    final chat = ChatMoodProvider(forcerModeLocal: true)
      ..terminerIntroduction();

    await tester.pumpWidget(
      _app(const MainScreen(), preferences, chatProvider: chat),
    );
    await tester.pump();

    final launcher = find.bySemanticsLabel('Ouvrir ChatMood');
    expect(launcher, findsOneWidget);
    expect(
      tester.getRect(launcher).center.dx,
      greaterThan(tester.getRect(find.byType(NavigationBar)).right),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('les préférences restent accessibles depuis la barre du haut', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    await tester.pumpWidget(_app(const MainScreen(), preferences));
    await tester.pumpAndSettle();

    final preferencesButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.tune),
    );
    expect(preferencesButton.onPressed, isNotNull);
    preferencesButton.onPressed!();
    await tester.pumpAndSettle();

    expect(find.byType(PreferencesScreen), findsOneWidget);
    expect(find.text('Préférences'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the shared theme uses the app font roles and transparent surfaces', () {
    final theme = buildMovieMindTheme();
    expect(theme.scaffoldBackgroundColor, Colors.transparent);
    expect(theme.navigationBarTheme.backgroundColor, Colors.transparent);
    expect(theme.textTheme.titleLarge?.fontFamily, 'Outfit');
    expect(theme.textTheme.titleSmall?.fontFamily, 'Plus Jakarta Sans');
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Plus Jakarta Sans');
    expect(theme.appBarTheme.titleTextStyle?.fontFamily, 'Outfit');
    expect(theme.appBarTheme.shape, isNotNull);
    expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
    expect(theme.dialogTheme.shape, isNotNull);
  });

  testWidgets('les genres sont lisibles sur Accueil et Pour vous', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    await tester.pumpWidget(_app(HomeScreen(onOpenTab: (_) {}), preferences));
    await tester.pumpAndSettle();
    final homeGenreText = tester.widget<Text>(
      find.descendant(
        of: find.byType(ActionChip).first,
        matching: find.byType(Text),
      ),
    );
    expect(homeGenreText.style?.color, Colors.white);

    await tester.pumpWidget(_app(const ForYouScreen(), preferences));
    await tester.pumpAndSettle();
    final preferenceGenreText = tester.widget<Text>(
      find.descendant(of: find.byType(Chip).first, matching: find.byType(Text)),
    );
    expect(preferenceGenreText.style?.color, Colors.white);
    expect(tester.takeException(), isNull);
  });

  testWidgets('À la une présente plusieurs films et se parcourt au toucher', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final featuredGenres = {
      MovieCatalog.animation,
      MovieCatalog.history,
      MovieCatalog.musical,
    };
    final preferences = UserPreferences()..setFavoriteGenres(featuredGenres);
    final initiallyFeatured = _featuredMoviesFor(featuredGenres);

    await tester.pumpWidget(_app(HomeScreen(onOpenTab: (_) {}), preferences));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('featured-carousel')), findsOneWidget);
    expect(initiallyFeatured, isNotEmpty);
    expect(
      find.byKey(
        ValueKey('featured-indicator-${initiallyFeatured.length - 1}'),
      ),
      findsOneWidget,
    );
    expect(find.text('1/${initiallyFeatured.length}'), findsOneWidget);
    expect(find.text(initiallyFeatured.first.title), findsOneWidget);

    final featuredMovie = initiallyFeatured.first;
    final featuredCard = find.byKey(
      ValueKey('featured-movie-${featuredMovie.id}'),
    );
    expect(
      find.descendant(
        of: featuredCard,
        matching: find.text('Genre · ${featuredMovie.genresLabel}'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: featuredCard,
        matching: find.text('${featuredMovie.year}'),
      ),
      findsOneWidget,
    );
    if (featuredMovie.imdbRating != null) {
      expect(
        find.descendant(
          of: featuredCard,
          matching: find.text(
            'IMDb ${featuredMovie.imdbRating!.toStringAsFixed(1)}',
          ),
        ),
        findsOneWidget,
      );
    }
    final parentalRating = featuredMovie.parentalGuide?.rating;
    if (parentalRating != null && parentalRating.isNotEmpty) {
      expect(
        find.descendant(of: featuredCard, matching: find.text(parentalRating)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: featuredCard,
        matching: find.text('${featuredMovie.durationMinutes} min'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: featuredCard,
        matching: find.textContaining('Réalisation ·'),
      ),
      findsNothing,
    );
    final tagline = featuredMovie.tagline;
    if (tagline != null && tagline.isNotEmpty) {
      expect(
        find.descendant(of: featuredCard, matching: find.text(tagline)),
        findsNothing,
      );
    }

    await tester.drag(
      find.byKey(const ValueKey('featured-carousel')),
      const Offset(-320, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('2/${initiallyFeatured.length}'), findsOneWidget);
    expect(find.text(initiallyFeatured[1].title), findsOneWidget);

    final updatedGenres = {
      MovieCatalog.biography,
      MovieCatalog.war,
      MovieCatalog.horror,
    };
    preferences.setFavoriteGenres(updatedGenres);
    final updatedFeatured = _featuredMoviesFor(updatedGenres);
    await tester.pumpAndSettle();
    expect(find.text('1/${updatedFeatured.length}'), findsOneWidget);
    expect(find.text(updatedFeatured.first.title), findsOneWidget);

    final detailButton = find.descendant(
      of: find.byKey(ValueKey('featured-movie-${updatedFeatured.first.id}')),
      matching: find.byTooltip('Découvrir ce film'),
    );
    await tester.tap(detailButton);
    await tester.pumpAndSettle();
    expect(find.byType(MovieDetailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('les indicateurs de À la une tiennent dans un écran étroit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(180, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    await tester.pumpWidget(_app(HomeScreen(onOpenTab: (_) {}), preferences));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('featured-carousel')), findsOneWidget);
    expect(find.byKey(const ValueKey('featured-indicator-4')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_app(const MainScreen(), preferences));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('le bouton de genres ouvre un filtre de catalogue', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);
    final popularGenre = const MovieCatalog().genrePopularity().first.key;

    await tester.pumpWidget(_app(HomeScreen(onOpenTab: (_) {}), preferences));
    await tester.pumpAndSettle();

    final genresButton = find.widgetWithText(TextButton, 'Choisir');
    expect(genresButton, findsOneWidget);
    await tester.tap(genresButton);
    await tester.pumpAndSettle();

    expect(find.text('Explorer par genre'), findsNWidgets(2));
    final genreChip = find.widgetWithText(
      ActionChip,
      '$popularGenre · ${const MovieCatalog().genrePopularity().first.value}',
    );
    expect(genreChip, findsOneWidget);
    await tester.tap(genreChip);
    await tester.pumpAndSettle();

    expect(find.text('Catalogue'), findsOneWidget);
    await tester.tap(find.text('Filtres et tri'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, popularGenre))
          .selected,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('les recommandations expliquent le calcul sans bandeau répété', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    await tester.pumpWidget(_app(const ForYouScreen(), preferences));
    await tester.pumpAndSettle();

    expect(find.text('Votre profil cinéma'), findsOneWidget);
    expect(find.textContaining('Simulation locale'), findsNothing);
    await tester.tap(find.byTooltip('Comment le score est calculé'));
    await tester.pumpAndSettle();
    expect(
      find.text('Comment sont établies les suggestions ?'),
      findsOneWidget,
    );
    expect(find.textContaining('Simulation locale'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('les préférences restent lisibles sur un petit écran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    await tester.pumpWidget(_app(const PreferencesScreen(), preferences));
    await tester.pumpAndSettle();

    expect(find.text('Ta signature cinéma'), findsOneWidget);
    expect(find.text('3/3 genres sélectionnés'), findsOneWidget);
    final selectedGenreCard = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byKey(const ValueKey('preference-genre-Science-fiction')),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(
      (selectedGenreCard.decoration! as BoxDecoration).color,
      const Color(0xFF32101A),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.scrollDirection == Axis.horizontal,
      ),
      findsOneWidget,
    );
    expect(
      find.text('Science-fiction  ·  Aventure  ·  Thriller'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('preference-genre-Science-fiction')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('les filtres du catalogue peuvent défiler sur téléphone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..setFavoriteGenres(_genres);

    await tester.pumpWidget(_app(const CatalogScreen(), preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filtres et tri'));
    await tester.pumpAndSettle();

    expect(find.text('Tous les genres'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('les favoris gardent une liste confortable sur téléphone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()..toggleFavorite('m01');

    await tester.pumpWidget(
      _app(FavoritesScreen(onBrowseCatalog: () {}), preferences),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MovieListTile), findsOneWidget);
    expect(find.text(const MovieCatalog().all.first.title), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
