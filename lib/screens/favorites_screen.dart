import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/movie_catalog.dart';
import '../models/user_preferences.dart';
import '../widgets/empty_state.dart';
import '../widgets/cinematic_app_bar.dart';
import '../widgets/movie_list_tile.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback onBrowseCatalog;
  final VoidCallback? onHome;
  final VoidCallback? onBack;
  final String title;

  const FavoritesScreen({
    super.key,
    required this.onBrowseCatalog,
    this.onHome,
    this.onBack,
    this.title = 'Favoris',
  });

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<MovieCatalog>();

    return Scaffold(
      appBar: CinematicAppBar(
        title: title,
        onBack: onBack ?? onHome,
        onHome: onHome,
      ),
      body: Consumer<UserPreferences>(
        builder: (context, prefs, child) {
          final favorites = catalog.all
              .where((m) => prefs.isFavorite(m.id))
              .toList();

          if (favorites.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'Aucun favori pour le moment',
              message:
                  'Ajoutez un film à vos favoris pour le retrouver facilement.',
              actionLabel: 'Parcourir le catalogue',
              onAction: onBrowseCatalog,
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          child: const Icon(Icons.favorite),
                        ),
                        title: Text(
                          '${favorites.length} '
                          '${favorites.length == 1 ? 'film enregistré' : 'films enregistrés'}',
                        ),
                        subtitle: const Text(
                          'Votre sélection personnelle, toujours à portée de main.',
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: favorites.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final movie = favorites[index];
                        final rating = prefs.ratingOf(movie.id);
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: MovieListTile(
                            movie: movie,
                            subtitle:
                                '${movie.genresLabel}\n'
                                '${movie.year} · '
                                '${rating == null ? 'Pas encore noté' : 'Votre note : $rating/5'}',
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
