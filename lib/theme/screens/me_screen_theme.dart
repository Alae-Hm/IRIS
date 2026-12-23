import 'package:material_ui/material_ui.dart';

abstract final class MeScreenTheme {
  static const wine = Color(0xFF5E0B1E);
  static const rose = Color(0xFFFF6B7F);
  static const text = Color(0xFFF4EAEC);
  static const mutedText = Color(0xFFD8B8BF);

  static const profileCard = BoxDecoration(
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

  static BoxDecoration actionIcon = BoxDecoration(
    color: wine.withValues(alpha: 0.45),
    borderRadius: BorderRadius.circular(13),
    border: Border.all(color: rose.withValues(alpha: 0.45)),
  );
}
