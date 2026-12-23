import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviemind/data/movie_catalog.dart';
import 'package:moviemind/models/user_preferences.dart';
import 'package:moviemind/screens/favorites_screen.dart';
import 'package:moviemind/widgets/favorite_button.dart';
import 'package:provider/provider.dart';

Widget wrap(UserPreferences prefs, Widget home) {
  return MultiProvider(
    providers: [
      Provider<MovieCatalog>(create: (_) => const MovieCatalog()),
      ChangeNotifierProvider<UserPreferences>.value(value: prefs),
    ],
    child: MaterialApp(home: home),
  );
}

void main() {
  testWidgets('un favori ajouté apparaît dans l\'écran Favoris', (
    tester,
  ) async {
    final prefs = UserPreferences();

    await tester.pumpWidget(
      wrap(prefs, const Scaffold(body: FavoriteButton(movieId: 'm01'))),
    );
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(prefs.isFavorite('m01'), isTrue);

    // Autre écran, même source de vérité.
    await tester.pumpWidget(
      wrap(prefs, FavoritesScreen(onBrowseCatalog: () {})),
    );
    await tester.pump();
    expect(find.text(const MovieCatalog().all.first.title), findsOneWidget);
  });

  testWidgets('écran Favoris vide affiche un état vide', (tester) async {
    await tester.pumpWidget(
      wrap(UserPreferences(), FavoritesScreen(onBrowseCatalog: () {})),
    );
    expect(find.text('Aucun favori pour le moment'), findsOneWidget);
  });
}
