import 'package:material_ui/material_ui.dart';

import '../app_typography.dart';

abstract final class WatchlistScreenTheme {
  static const background = Colors.transparent;
  static const card = Color(0xD9190910);
  static const accent = Color(0xFFFF2458);
  static const border = Color(0xFF78152F);
  static const posterPlaceholder = Colors.white54;
  static const emptyDescriptionColor = Colors.white60;
  static const movieMetadata = Color(0xFFE9B9C8);
  static BoxDecoration movieCard(Color card, Color border) => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(23),
    border: Border.all(color: border, width: 1.3),
  );
  static const count = TextStyle(color: accent, fontSize: 14);
  static const emptyTitle = TextStyle(
    fontFamily: AppTypography.displayFamily,
    color: Colors.white,
    fontSize: 23,
    fontWeight: FontWeight.w700,
  );
  static const emptyDescription = TextStyle(
    color: emptyDescriptionColor,
    fontSize: 15,
  );
  static const movieTitle = TextStyle(
    fontFamily: AppTypography.bodyFamily,
    color: Colors.white,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );
  static const movieDetails = TextStyle(color: movieMetadata, fontSize: 14);
}
