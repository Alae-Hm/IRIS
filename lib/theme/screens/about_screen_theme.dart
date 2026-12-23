import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../app_typography.dart';

abstract final class AboutScreenTheme {
  static const brandTitle = TextStyle(
    fontFamily: AppTypography.displayFamily,
    fontSize: 40,
    fontWeight: FontWeight.w800,
    letterSpacing: 6,
  );
  static const tagline = TextStyle(
    fontSize: 20,
    fontStyle: FontStyle.italic,
    color: AppTheme.lightBurgundy,
  );
  static const sectionTitle = TextStyle(
    fontFamily: AppTypography.displayFamily,
    fontSize: 25,
    fontWeight: FontWeight.w700,
  );
  static const body = TextStyle(
    fontSize: 17,
    height: 1.7,
    color: Colors.white70,
  );
}
