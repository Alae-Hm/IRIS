import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../app_typography.dart';

abstract final class AuthFormScreenTheme {
  static const formCard = BoxDecoration(
    color: Color(0xFF191316),
    borderRadius: BorderRadius.all(Radius.circular(20)),
    border: Border.fromBorderSide(BorderSide(color: Colors.white12)),
  );
  static const brandTitle = TextStyle(
    fontFamily: AppTypography.displayFamily,
    fontSize: 35,
    fontWeight: FontWeight.w800,
    letterSpacing: 6,
  );
  static const tagline = TextStyle(
    fontStyle: FontStyle.italic,
    color: AppTheme.lightBurgundy,
  );
  static const formTitle = TextStyle(
    fontFamily: AppTypography.displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );
  static const supportingText = TextStyle(color: Colors.white70);
  static const footer = TextStyle(color: Colors.white54);
}
