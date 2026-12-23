import 'package:material_ui/material_ui.dart';

abstract final class HomeScreenTheme {
  static const heroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x66000000), Color(0x18000000), Color(0xF2000000)],
    stops: [0, 0.35, 1],
  );
  static const heroRating = Color(0xFFE8B64C);
  static const heroTextColor = Colors.white;
  static const heroSecondaryTextColor = Colors.white70;
  static const favoriteUnselectedColor = Colors.white;
  static const favoriteButtonForeground = Colors.black;
  static const heroShadowColor = Colors.black87;
  static const detailButtonColor = Color(0xFFB3132F);
  static const heroFavoriteBackground = BoxDecoration(
    color: Colors.black54,
    borderRadius: BorderRadius.all(Radius.circular(30)),
  );
  static const indicatorSelected = Color(0xFFB3132F);
  static const indicatorUnselected = Color(0xFF51484A);
  static const cardBorder = Color(0xFF78152F);
  static const cardHighlight = Color(0xFFFF6B7F);
  static const cardSurface = Color(0xE6190910);
  static const detailText = Color(0xFFF3E8EA);
  static BoxDecoration movieCardFrame(bool highlighted) => BoxDecoration(
    color: cardSurface,
    borderRadius: BorderRadius.circular(15),
    border: Border.all(
      color: highlighted ? cardHighlight : cardBorder,
      width: highlighted ? 1.4 : 1,
    ),
    boxShadow: [
      BoxShadow(
        color: (highlighted ? cardHighlight : cardBorder).withValues(
          alpha: highlighted ? 0.3 : 0.16,
        ),
        blurRadius: highlighted ? 18 : 12,
        spreadRadius: 0.5,
      ),
    ],
  );
  static BoxDecoration indicator(bool selected) => BoxDecoration(
    color: selected ? indicatorSelected : indicatorUnselected,
    borderRadius: BorderRadius.circular(8),
  );
  static const pillDecoration = BoxDecoration(
    color: Colors.black54,
    borderRadius: BorderRadius.all(Radius.circular(30)),
    border: Border.fromBorderSide(BorderSide(color: Colors.white24)),
  );
}
