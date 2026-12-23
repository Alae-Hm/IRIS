import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviemind/main.dart';
import 'package:moviemind/models/user_preferences.dart';
import 'package:moviemind/providers/auth_provider.dart';
import 'package:moviemind/providers/chat_mood_provider.dart';
import 'package:moviemind/screens/questionnaire_screen.dart';
import 'package:moviemind/screens/welcome_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Explorer ouvre le QCM et les retours retrouvent l’accueil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = UserPreferences()
      ..setFavoriteGenres({'Aventure', 'Thriller', 'Science-fiction'});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UserPreferences>.value(value: preferences),
          ChangeNotifierProvider(
            create: (_) => AuthProvider(firebaseAvailable: false),
          ),
          ChangeNotifierProvider(
            create: (_) => ChatMoodProvider(forcerModeLocal: true),
          ),
        ],
        child: const MovieMindApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    final explore = find.widgetWithText(FilledButton, 'Explorer sans compte');
    final login = find.widgetWithText(
      OutlinedButton,
      'Se connecter ou créer un compte',
    );
    await tester.ensureVisible(explore);
    expect(tester.getCenter(explore).dy, tester.getCenter(login).dy);
    expect(tester.takeException(), isNull);

    for (final tooltip in ['Retour', "Retour à l'accueil"]) {
      await tester.tap(explore);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(QuestionnaireScreen), findsOneWidget);
      await tester.tap(find.byTooltip(tooltip));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(QuestionnaireScreen), findsNothing);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
