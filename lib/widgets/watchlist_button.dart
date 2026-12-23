import 'package:material_ui/material_ui.dart';

import '../data/watchlist_manager.dart';
import '../models/movie.dart';
import 'authentication_prompt.dart';

class WatchlistButton extends StatelessWidget {
  final Movie movie;

  const WatchlistButton({super.key, required this.movie});

  static const Color accent = Color(0xFFFF285B);
  static const Color darkBurgundy = Color(0xFF270B14);

  @override
  Widget build(BuildContext context) {
    final manager = WatchlistManager.instance;

    return AnimatedBuilder(
      animation: manager,
      builder: (context, child) {
        final isAdded = manager.contains(movie);

        return SizedBox(
          width: double.infinity,
          height: 57,
          child: ElevatedButton.icon(
            onPressed: () {
              if (!requireSignedInAccount(context)) return;
              if (isAdded) {
                manager.removeMovie(movie);
              } else {
                manager.addMovie(movie);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(
                            Icons.bookmark_added_rounded,
                            color: Colors.white,
                          ),
                          SizedBox(width: 10),
                          Expanded(child: Text('Film ajouté à votre liste')),
                        ],
                      ),
                      duration: Duration(seconds: 2),
                    ),
                  );
              }
            },
            icon: Icon(
              isAdded ? Icons.check_circle : Icons.add_circle_outline,
              size: 25,
            ),
            label: Text(
              isAdded ? 'Dans ma liste' : 'Ajouter à ma liste',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isAdded ? darkBurgundy : accent,
              foregroundColor: Colors.white,
              elevation: isAdded ? 0 : 5,
              shadowColor: accent.withValues(alpha: 0.35),
              side: BorderSide(
                color: accent.withValues(alpha: 0.8),
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
          ),
        );
      },
    );
  }
}

class WatchlistIconButton extends StatelessWidget {
  final Movie movie;
  final Color color;

  const WatchlistIconButton({
    super.key,
    required this.movie,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WatchlistManager.instance,
      builder: (context, child) {
        final isAdded = WatchlistManager.instance.contains(movie);
        return IconButton(
          tooltip: isAdded ? 'Retirer de ma liste' : 'Ajouter à ma liste',
          color: color,
          icon: Icon(isAdded ? Icons.bookmark : Icons.bookmark_outline),
          onPressed: () {
            if (!requireSignedInAccount(context)) return;
            WatchlistManager.instance.toggleMovie(movie);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(
                        isAdded
                            ? Icons.bookmark_remove_rounded
                            : Icons.bookmark_added_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isAdded
                              ? 'Film retiré de votre liste'
                              : 'Film ajouté à votre liste',
                        ),
                      ),
                    ],
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
          },
        );
      },
    );
  }
}
