import 'package:material_ui/material_ui.dart';

abstract final class PreferencesScreenTheme {
  static const strip = Color(0xFF8F1530);
  static const selectedGenreBackground = Color(0xFF32101A);
  static const unselectedGenreBackground = Color(0xFF151013);
  static const selectedGenreBorder = Color(0xFFFF6B7F);
  static const unselectedGenreBorder = Color(0xFF6D293A);
  static const detailText = Color(0xFFF4EAEC);
  static const heroCard = BoxDecoration(
    borderRadius: BorderRadius.all(Radius.circular(22)),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF3B0A19), Color(0xE6100B0D), Color(0xE6100B0D)],
    ),
    border: Border.fromBorderSide(BorderSide(color: Color(0xAAFF6B7F))),
    boxShadow: [
      BoxShadow(
        color: Color(0x3DB3132F),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ],
  );
  static const reelIcon = BoxDecoration(
    shape: BoxShape.circle,
    gradient: LinearGradient(colors: [Color(0xFFE23756), Color(0xFF81132C)]),
    boxShadow: [
      BoxShadow(color: Color(0x665E0B1E), blurRadius: 15, spreadRadius: 1),
    ],
  );
  static const filmStripFrame = BoxDecoration(
    color: Color(0xFF250A12),
    borderRadius: BorderRadius.all(Radius.circular(17)),
    border: Border.fromBorderSide(BorderSide(color: Color(0xFF8F1530))),
    boxShadow: [
      BoxShadow(color: Color(0x335E0B1E), blurRadius: 18, spreadRadius: 1),
    ],
  );
  static const perforation = BoxDecoration(
    color: Color(0xFF2A0710),
    borderRadius: BorderRadius.all(Radius.circular(3)),
    border: Border.fromBorderSide(BorderSide(color: Color(0x55FF8090))),
  );
  static const selectedSummary = BoxDecoration(
    color: Color(0xCC140B0F),
    borderRadius: BorderRadius.all(Radius.circular(13)),
    border: Border.fromBorderSide(BorderSide(color: Color(0x665E0B1E))),
  );
  static const saveButton = BoxDecoration(
    borderRadius: BorderRadius.all(Radius.circular(15)),
    boxShadow: [
      BoxShadow(color: Color(0x665E0B1E), blurRadius: 20, offset: Offset(0, 7)),
    ],
  );
  static const genreLabel = TextStyle(
    color: detailText,
    fontWeight: FontWeight.w600,
  );
  static BoxDecoration genreCard(bool selected) => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: selected
          ? [selectedGenreBackground, const Color(0xFF17090F)]
          : [unselectedGenreBackground, const Color(0xFF0D0A0C)],
    ),
    color: selected ? selectedGenreBackground : unselectedGenreBackground,
    borderRadius: BorderRadius.circular(15),
    border: Border.all(
      color: selected ? selectedGenreBorder : unselectedGenreBorder,
      width: selected ? 1.5 : 1,
    ),
    boxShadow: [
      BoxShadow(
        color: strip.withValues(alpha: selected ? 0.3 : 0.12),
        blurRadius: selected ? 16 : 9,
        offset: const Offset(0, 5),
      ),
    ],
  );

  static const genreIcons = [
    Icons.auto_awesome,
    Icons.explore_outlined,
    Icons.sentiment_very_satisfied_outlined,
    Icons.theater_comedy_outlined,
    Icons.local_fire_department_outlined,
    Icons.auto_awesome_outlined,
    Icons.animation_outlined,
    Icons.favorite_border,
    Icons.policy_outlined,
    Icons.bolt_outlined,
    Icons.nightlight_outlined,
    Icons.history_edu_outlined,
    Icons.shield_outlined,
    Icons.search,
    Icons.family_restroom_outlined,
    Icons.music_note_outlined,
    Icons.person_outline,
  ];
}
