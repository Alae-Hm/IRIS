import 'package:material_ui/material_ui.dart';

import '../data/watchlist_manager.dart';
import '../theme/screens/watchlist_screen_theme.dart';
import '../widgets/cinematic_app_bar.dart';

class WatchlistScreen extends StatelessWidget {
  final String Function(Object movie) titleOf;
  final String? Function(Object movie) posterUrlOf;
  final String? Function(Object movie)? yearOf;
  final String? Function(Object movie)? genresOf;

  const WatchlistScreen({
    super.key,
    required this.titleOf,
    required this.posterUrlOf,
    this.yearOf,
    this.genresOf,
  });

  static const Color background = WatchlistScreenTheme.background;
  static const Color cardColor = WatchlistScreenTheme.card;
  static const Color accent = WatchlistScreenTheme.accent;
  static const Color borderColor = WatchlistScreenTheme.border;

  @override
  Widget build(BuildContext context) {
    final manager = WatchlistManager.instance;

    return Scaffold(
      backgroundColor: background,
      appBar: CinematicAppBar(
        title: 'Ma liste',
        actions: [
          IconButton(
            tooltip: 'Vider la liste',
            onPressed: manager.movies.isEmpty
                ? null
                : () => _confirmClear(context, manager),
            icon: const Icon(Icons.delete_outline, color: accent),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: manager,
          builder: (context, child) {
            final movies = manager.movies;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  children: [
                    if (movies.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                        child: Text(
                          '${movies.length} '
                          '${movies.length == 1 ? 'film' : 'films'}',
                          textAlign: TextAlign.center,
                          style: WatchlistScreenTheme.count,
                        ),
                      ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: movies.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.movie_creation_outlined,
                                    color: accent,
                                    size: 85,
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    'Votre liste est vide',
                                    style: WatchlistScreenTheme.emptyTitle,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Ajoutez des films que vous souhaitez voir.',
                                    textAlign: TextAlign.center,
                                    style:
                                        WatchlistScreenTheme.emptyDescription,
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              itemCount: movies.length,
                              itemBuilder: (context, index) {
                                final movie = movies[index];
                                final title = titleOf(movie);
                                final poster = posterUrlOf(movie);
                                final year = yearOf?.call(movie);
                                final genres = genresOf?.call(movie);

                                return Container(
                                  height: 145,
                                  margin: const EdgeInsets.only(bottom: 17),
                                  decoration: WatchlistScreenTheme.movieCard(
                                    cardColor,
                                    borderColor,
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                              left: Radius.circular(21),
                                            ),
                                        child: SizedBox(
                                          width: 125,
                                          height: 145,
                                          child:
                                              poster != null &&
                                                  poster.isNotEmpty
                                              ? (poster.startsWith('assets/')
                                                    ? Image.asset(
                                                        poster,
                                                        fit: BoxFit.cover,
                                                        errorBuilder:
                                                            (
                                                              _,
                                                              _,
                                                              _,
                                                            ) => const Icon(
                                                              Icons.movie,
                                                              color: WatchlistScreenTheme
                                                                  .posterPlaceholder,
                                                              size: 45,
                                                            ),
                                                      )
                                                    : Image.network(
                                                        poster,
                                                        fit: BoxFit.cover,
                                                        errorBuilder:
                                                            (
                                                              _,
                                                              _,
                                                              _,
                                                            ) => const Icon(
                                                              Icons.movie,
                                                              color: WatchlistScreenTheme
                                                                  .posterPlaceholder,
                                                              size: 45,
                                                            ),
                                                      ))
                                              : const Icon(
                                                  Icons.movie,
                                                  color: WatchlistScreenTheme
                                                      .posterPlaceholder,
                                                  size: 45,
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 17),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: WatchlistScreenTheme
                                                  .movieTitle,
                                            ),
                                            const SizedBox(height: 10),
                                            if (year != null || genres != null)
                                              Text(
                                                [
                                                  if (year != null &&
                                                      year.isNotEmpty)
                                                    year,
                                                  if (genres != null &&
                                                      genres.isNotEmpty)
                                                    genres,
                                                ].join('  •  '),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: WatchlistScreenTheme
                                                    .movieDetails,
                                              ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          manager.removeMovie(movie);
                                          ScaffoldMessenger.of(context)
                                            ..hideCurrentSnackBar()
                                            ..showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Film retiré de votre liste',
                                                ),
                                              ),
                                            );
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: accent,
                                          size: 31,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                    ],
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
      ),
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    WatchlistManager manager,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vider la liste ?'),
        content: const Text('Tous les films seront retirés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      for (final movie in manager.movies.toList()) {
        manager.removeMovie(movie);
      }
    }
  }
}
