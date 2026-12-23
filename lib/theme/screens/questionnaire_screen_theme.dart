import 'package:material_ui/material_ui.dart';

import '../../data/movie_catalog.dart';

abstract final class QuestionnaireScreenTheme {
  static const background = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF080608), Color(0xFF17090F), Color(0xFF090709)],
    ),
  );
  static const unselectedGenreBackground = Color(0xFF100B0D);
  static const unselectedGenreBorder = Color(0x55FFFFFF);
  static const selectedGenreBackground = Color(0xFF4A0D1D);
  static const selectedGenreBorder = Color(0xFFB3132F);
  static TextStyle genreLabel(bool selected) => TextStyle(
    color: selected ? const Color(0xFFFF6B7F) : const Color(0xFFE0D6D9),
    fontSize: 12,
    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
  );

  static IconData genreIcon(String genre) => switch (genre) {
    MovieCatalog.scienceFiction => Icons.rocket_launch_outlined,
    MovieCatalog.adventure => Icons.explore_outlined,
    MovieCatalog.comedy => Icons.sentiment_satisfied_alt_outlined,
    MovieCatalog.drama => Icons.theaters_outlined,
    MovieCatalog.thriller => Icons.psychology_outlined,
    MovieCatalog.fantasy => Icons.auto_awesome_outlined,
    MovieCatalog.animation => Icons.movie_filter_outlined,
    MovieCatalog.romance => Icons.favorite_border,
    MovieCatalog.crime => Icons.local_police_outlined,
    MovieCatalog.action => Icons.flash_on_outlined,
    MovieCatalog.horror => Icons.visibility_off_outlined,
    MovieCatalog.history => Icons.history,
    MovieCatalog.war => Icons.shield_outlined,
    MovieCatalog.mystery => Icons.help_outline,
    MovieCatalog.family => Icons.family_restroom,
    MovieCatalog.musical => Icons.music_note_outlined,
    MovieCatalog.biography => Icons.person_outline,
    MovieCatalog.documentary => Icons.menu_book_outlined,
    _ => Icons.local_movies_outlined,
  };

  static BoxDecoration genreCard(bool selected) => BoxDecoration(
    color: selected ? selectedGenreBackground : unselectedGenreBackground,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: selected ? selectedGenreBorder : unselectedGenreBorder,
      width: selected ? 1.5 : 1,
    ),
    boxShadow: selected
        ? const [
            BoxShadow(
              color: Color(0x557A1730),
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ]
        : const [],
  );
}
