import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user_preferences.dart';
import 'authentication_prompt.dart';

class FavoriteButton extends StatelessWidget {
  final String movieId;
  final bool showSnackBar;
  final Color? unselectedColor;
  final Color? selectedColor;

  const FavoriteButton({
    super.key,
    required this.movieId,
    this.showSnackBar = false,
    this.unselectedColor,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<UserPreferences>(
      builder: (context, prefs, child) {
        final selected = prefs.isFavorite(movieId);
        return IconButton(
          tooltip: selected ? 'Retirer des favoris' : 'Ajouter aux favoris',
          color: selected ? selectedColor ?? Colors.red : unselectedColor,
          icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
          onPressed: () {
            if (!requireSignedInAccount(context)) return;
            prefs.toggleFavorite(movieId);
            if (showSnackBar) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.favorite_border_rounded
                              : Icons.favorite_rounded,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            selected
                                ? 'Retiré des favoris'
                                : 'Ajouté aux favoris',
                          ),
                        ),
                      ],
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
            }
          },
        );
      },
    );
  }
}
