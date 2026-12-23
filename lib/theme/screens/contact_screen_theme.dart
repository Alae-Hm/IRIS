import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../app_typography.dart';

abstract final class ContactScreenTheme {
  static const background = BoxDecoration(color: Colors.transparent);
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
  static const pageTitle = TextStyle(
    fontFamily: AppTypography.displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );
  static const introduction = TextStyle(
    fontSize: 16,
    color: AppTheme.lightBurgundy,
  );
  static const footer = TextStyle(color: Colors.white54, fontSize: 12);
  static const fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );
}
