import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'data/movie_catalog.dart';
import 'data/recommendation_engine.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_mood_provider.dart';
import 'models/user_preferences.dart';
import 'screens/main_screen.dart';
import 'screens/questionnaire_screen.dart';
import 'screens/welcome_screen.dart';
import 'player/movie_player_view.dart';
import 'widgets/cinematic_background.dart';
import 'widgets/curtain_animation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final iosBundleMismatch =
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.iOS &&
      DefaultFirebaseOptions.ios.iosBundleId != 'com.example.moviemind';

  final supportsFirebase =
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      (defaultTargetPlatform == TargetPlatform.iOS && !iosBundleMismatch);

  var firebaseAvailable = false;
  String? firebaseUnavailableMessage;

  if (iosBundleMismatch) {
    firebaseUnavailableMessage =
        'La configuration Firebase iOS ne correspond pas '
        'à l’identifiant de cette application. '
        'Régénérez-la pour com.example.moviemind.';

    debugPrint(firebaseUnavailableMessage);
  } else if (supportsFirebase) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      
      firebaseAvailable = true;
    } on Exception catch (error, stackTrace) {
      debugPrint('Firebase initialization failed: $error\n$stackTrace');

      firebaseUnavailableMessage =
          'Les services de compte ne sont pas disponibles. '
          'Vous pouvez continuer en mode invité.';
    }
  } else {
    firebaseUnavailableMessage =
        'Les comptes ne sont pas configurés sur cet appareil. '
        'Vous pouvez continuer en mode invité.';
  }

  runApp(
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
          create: (_) => AuthProvider(firebaseAvailable: firebaseAvailable),
        ),

        ChangeNotifierProvider<ChatMoodProvider>(
          create: (_) => ChatMoodProvider(),
        ),
      ],

      child: MovieMindApp(
        firebaseUnavailableMessage: firebaseUnavailableMessage,
      ),
    ),
  );
}

class MovieMindApp extends StatefulWidget {
  final String? firebaseUnavailableMessage;

  const MovieMindApp({super.key, this.firebaseUnavailableMessage});

  @override
  State<MovieMindApp> createState() => _MovieMindAppState();
}

enum _AppDestination { welcome, home }

class _MovieMindAppState extends State<MovieMindApp> {
  _AppDestination _destination = _AppDestination.welcome;

  void _enterApp(BuildContext context) {
    final auth = context.read<AuthProvider>();

    if (auth.isLoading) return;

    final preferences = context.read<UserPreferences>();
    final cloudGenres = auth.preferredGenres.toSet();

    if (auth.isSignedIn &&
        cloudGenres.length == UserPreferences.requiredGenreCount) {
      preferences.setFavoriteGenres(cloudGenres);

      setState(() {
        _destination = _AppDestination.home;
      });

      return;
    }

    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => QuestionnaireScreen(
          onCompleted: () {
            setState(() {
              _destination = _AppDestination.home;
            });

            Navigator.of(routeContext).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IRIS',
      theme: buildMovieMindTheme(),
      navigatorObservers: [moviePlayerRouteObserver],

      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [const CinematicBackground(), ?child],
      ),

      home: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (_destination == _AppDestination.home) {
            return MainScreen(
              onReturnToWelcome: () {
                setState(() {
                  _destination = _AppDestination.welcome;
                });
              },
            );
          }

          return CurtainAnimation(
            child: WelcomeScreen(
              firebaseUnavailableMessage:
                  widget.firebaseUnavailableMessage ?? auth.errorMessage,

              onExplore: () => _enterApp(context),
            ),
          );
        },
      ),
    );
  }
}
