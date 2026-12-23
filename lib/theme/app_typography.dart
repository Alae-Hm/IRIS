import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const displayFamily = 'Outfit';
  static const bodyFamily = 'Plus Jakarta Sans';

  static const brand = TextStyle(
    fontFamily: displayFamily,
    fontWeight: FontWeight.w800,
  );
  static const heading = TextStyle(
    fontFamily: displayFamily,
    fontWeight: FontWeight.w700,
  );
  static const movieTitle = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w700,
  );
  static const navigation = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w500,
  );
  static const genreFilter = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w600,
  );
}
