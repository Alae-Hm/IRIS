import 'package:material_ui/material_ui.dart';

import '../app_typography.dart';

abstract final class MovieDetailScreenTheme {
  static const noir = Color(0xFF000000);
  static const cherry = Color(0xFF17060A);
  static const wine = Color(0xFF5E0B1E);
  static const rouge = Color(0xFFB3132F);
  static const blanc = Color(0xFFF8F3F3);
  static const gris = Color(0xFFBFAEB1);
  static const or = Color(0xFFE8B64C);
  static const lightAccent = Color(0xFFFF6B7F);
  static const recommendationCard = Color(0xFF100609);
  static const surfaceTint = Colors.transparent;
  static const detailDivider = BoxDecoration(
    gradient: LinearGradient(colors: [noir, rouge, noir]),
  );
  static const posterCard = BoxDecoration(
    color: blanc,
    borderRadius: BorderRadius.all(Radius.circular(6)),
    boxShadow: [
      BoxShadow(
        color: Color(0x66B3132F),
        blurRadius: 36,
        offset: Offset(0, 10),
      ),
    ],
  );
  static const parentalBadge = BoxDecoration(
    color: Colors.transparent,
    border: Border.fromBorderSide(BorderSide(color: rouge, width: 1.5)),
    borderRadius: BorderRadius.all(Radius.circular(6)),
  );
  static final genreBadge = BoxDecoration(
    color: wine.withValues(alpha: 0.5),
    border: Border.all(color: rouge.withValues(alpha: 0.7)),
    borderRadius: BorderRadius.circular(10),
  );
  static final heroScrim = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        noir.withValues(alpha: 0.7),
        cherry.withValues(alpha: 0.85),
        noir,
      ],
      stops: const [0, 0.48, 1],
    ),
  );
  static final sectionHeader = BoxDecoration(
    gradient: LinearGradient(colors: [wine.withValues(alpha: 0.9), cherry]),
    border: const Border(left: BorderSide(color: rouge, width: 4)),
  );
  static final commonGenreBadge = BoxDecoration(
    color: noir.withValues(alpha: 0.82),
    borderRadius: BorderRadius.circular(6),
  );
  static final castCard = BoxDecoration(
    color: noir,
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: wine.withValues(alpha: 0.4)),
  );
  static const ratingDot = BoxDecoration(
    color: noir,
    borderRadius: BorderRadius.all(Radius.circular(3)),
  );
  static const sectionHeading = TextStyle(
    fontFamily: AppTypography.displayFamily,
    fontWeight: FontWeight.w700,
    color: blanc,
  );
  static const movieTitle = TextStyle(
    fontFamily: AppTypography.bodyFamily,
    fontWeight: FontWeight.w700,
    color: blanc,
  );
  static const taglineFont = 'Courier';
  static const taglineFontFallback = ['monospace'];
  static const watchedButtonLabel = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 13,
    letterSpacing: 0.3,
  );
  static const parentalRating = TextStyle(
    color: blanc,
    fontWeight: FontWeight.w800,
    fontSize: 12,
  );
  static TextStyle tagline(bool small) => TextStyle(
    fontFamily: taglineFont,
    fontFamilyFallback: taglineFontFallback,
    color: gris,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w600,
    fontSize: small ? 13 : 16,
    letterSpacing: 0.5,
  );
  static const genreLabel = TextStyle(
    color: blanc,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );
  static const fact = TextStyle(
    color: blanc,
    fontWeight: FontWeight.w600,
    fontSize: 13,
  );
  static const synopsis = TextStyle(color: blanc, fontSize: 15, height: 1.65);
  static const recommendationGenres = TextStyle(
    color: or,
    fontSize: 10,
    fontWeight: FontWeight.w700,
  );
  static const recommendationTitle = TextStyle(
    color: blanc,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
  static const recommendationYear = TextStyle(color: gris, fontSize: 11);
  static const castActor = TextStyle(color: blanc, fontWeight: FontWeight.w700);
  static const castRole = TextStyle(color: gris, fontSize: 12);
  static const creditLabel = TextStyle(color: gris, fontSize: 12);
  static const ratingLabel = TextStyle(color: gris);
  static const recommendationExplanation = TextStyle(color: gris, fontSize: 13);
  static const emptyRecommendationExplanation = TextStyle(
    color: gris,
    height: 1.5,
  );
}
