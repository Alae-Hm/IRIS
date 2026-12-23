import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviemind/app_theme.dart';
import 'package:moviemind/data/movie_catalog.dart';
import 'package:moviemind/data/recommendation_engine.dart';
import 'package:moviemind/main.dart';
import 'package:moviemind/models/user_preferences.dart';
import 'package:moviemind/providers/auth_provider.dart';
import 'package:moviemind/providers/chat_mood_provider.dart';
import 'package:moviemind/screens/main_screen.dart';
import 'package:moviemind/screens/questionnaire_screen.dart';
import 'package:moviemind/screens/welcome_screen.dart';
import 'package:moviemind/services/chat_mood_service.dart';
import 'package:moviemind/widgets/chat_mood_widget.dart';
import 'package:moviemind/widgets/cinematic_background.dart';
import 'package:provider/provider.dart';

void main() {
  test('account actions report when Firebase is unavailable', () async {
    final auth = AuthProvider(firebaseAvailable: false);

    await expectLater(
      auth.signIn('person@example.com', 'password'),
      throwsA(isA<UserAuthException>()),
    );

    auth.dispose();
  });

  testWidgets('welcome clearly keeps guest browsing available offline', (
    tester,
  ) async {
    final auth = AuthProvider(firebaseAvailable: false);
    final chat = ChatMoodProvider(forcerModeLocal: true);

    var explored = false;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<ChatMoodProvider>.value(value: chat),
        ],
        child: MaterialApp(
          theme: buildMovieMindTheme(),
          home: WelcomeScreen(
            firebaseUnavailableMessage: 'Services cloud indisponibles.',
            onExplore: () => explored = true,
          ),
        ),
      ),
    );

    expect(
      find.text('Les services de compte sont momentanément indisponibles.'),
      findsOneWidget,
    );
    expect(find.text('Explorer sans compte'), findsOneWidget);
    expect(find.text('Se connecter ou créer un compte'), findsOneWidget);

    await tester.tap(find.text('Explorer sans compte'));

    expect(explored, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guest welcome leads into questionnaire and the main app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<MovieCatalog>(create: (_) => const MovieCatalog()),
          Provider<RecommendationEngine>(
            create: (_) => const RecommendationEngine(),
          ),
          ChangeNotifierProvider<UserPreferences>(
            create: (_) => UserPreferences(),
          ),
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(firebaseAvailable: false),
          ),
          ChangeNotifierProvider<ChatMoodProvider>(
            create: (_) => ChatMoodProvider(forcerModeLocal: true),
          ),
        ],
        child: const MovieMindApp(
          firebaseUnavailableMessage: 'Services cloud indisponibles.',
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 6));
    await tester.pump();

    expect(find.byType(CinematicBackground), findsOneWidget);
    expect(find.text('Explorer sans compte'), findsOneWidget);

    await tester.tap(find.text('Explorer sans compte'));
    await tester.pump();

    expect(find.byType(QuestionnaireScreen), findsOneWidget);

    for (final genre in MovieCatalog.allGenres.take(3)) {
      final genreLabel = find.text(genre).first;

      await tester.ensureVisible(genreLabel);
      await tester.tap(genreLabel);
      await tester.pump();
    }

    final continueButton = find.text('Découvrir le catalogue');

    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pump();
    await tester.pump();

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text('IRIS'), findsOneWidget);

    final chatButton = find.bySemanticsLabel('Ouvrir ChatMood');

    expect(chatButton, findsOneWidget);

    await tester.tap(chatButton);
    await tester.pump();

    expect(find.text('ChatMood'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('ChatMood fallback recommends films from the IRIS catalog', () {
    final service = ChatMoodService();

    final genres = service.detecterGenres('Je suis triste et je veux rire');

    final recommendations = service.recommander(
      genresHumeur: genres,
      genresPreferes: ['Animation', 'Comédie', 'Aventure'],
    );

    expect(genres, contains('Comédie'));
    expect(recommendations, isNotEmpty);

    expect(
      recommendations.every(
        (recommendation) => MovieCatalog.movies.contains(recommendation.film),
      ),
      isTrue,
    );
  });

  testWidgets('ChatMood offers mood prompts and local movie recommendations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final preferences = UserPreferences()
      ..setFavoriteGenres({'Animation', 'Comédie', 'Aventure'});

    final auth = AuthProvider(firebaseAvailable: false);

    final chat = ChatMoodProvider(forcerModeLocal: true)
      ..terminerIntroduction();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<MovieCatalog>(create: (_) => const MovieCatalog()),
          Provider<RecommendationEngine>(
            create: (_) => const RecommendationEngine(),
          ),
          ChangeNotifierProvider<UserPreferences>.value(value: preferences),
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<ChatMoodProvider>.value(value: chat),
        ],
        child: MaterialApp(
          theme: buildMovieMindTheme(),
          home: const Scaffold(body: Center(child: ChatMoodWidget())),
        ),
      ),
    );

    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump();

    expect(find.text('ChatMood'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, '😂 Rire'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionChip, '😂 Rire'));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(chat.messages.last.films, isNotEmpty);
    expect(chat.modeLocal, isTrue);
    expect(tester.takeException(), isNull);
  });
}
