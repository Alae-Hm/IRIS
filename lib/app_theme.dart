import 'package:material_ui/material_ui.dart';

import 'theme/app_typography.dart';

const _noir = Color(0xFF000000);
const _surface = Color(0xFF100B0D);
const _wine = Color(0xFF5E0B1E);
const _rouge = Color(0xFFB3132F);
const _blanc = Color(0xFFF8F3F3);
const _pink = Color(0xFFFF6B7F);

ThemeData buildMovieMindTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: _rouge,
        brightness: Brightness.dark,
      ).copyWith(
        primary: _pink,
        secondary: const Color(0xFFE8B64C),
        surface: _noir,
        surfaceContainerLowest: _noir,
        surfaceContainerLow: _noir,
        surfaceContainer: _surface,
        surfaceContainerHigh: _surface,
        surfaceContainerHighest: _surface,
      );

  final baseTextTheme = Typography.whiteCupertino
      .apply(
        fontFamily: AppTypography.bodyFamily,
        bodyColor: _blanc,
        displayColor: _blanc,
      )
      .copyWith(
        displayLarge: Typography.whiteCupertino.displayLarge?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w800,
        ),
        displayMedium: Typography.whiteCupertino.displayMedium?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w800,
        ),
        displaySmall: Typography.whiteCupertino.displaySmall?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w800,
        ),
        headlineLarge: Typography.whiteCupertino.headlineLarge?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: Typography.whiteCupertino.headlineMedium?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: Typography.whiteCupertino.headlineSmall?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: Typography.whiteCupertino.titleLarge?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: Typography.whiteCupertino.titleMedium?.copyWith(
          fontFamily: AppTypography.displayFamily,
          fontWeight: FontWeight.w700,
        ),
        titleSmall: Typography.whiteCupertino.titleSmall?.copyWith(
          fontFamily: AppTypography.bodyFamily,
          fontWeight: FontWeight.w700,
        ),
        labelLarge: Typography.whiteCupertino.labelLarge?.copyWith(
          fontFamily: AppTypography.bodyFamily,
          fontWeight: FontWeight.w500,
        ),
        labelSmall: Typography.whiteCupertino.labelSmall?.copyWith(
          fontFamily: AppTypography.bodyFamily,
          fontWeight: FontWeight.w500,
        ),
        bodySmall: Typography.whiteCupertino.bodySmall?.copyWith(
          fontFamily: AppTypography.bodyFamily,
          fontWeight: FontWeight.w500,
        ),
      )
      .apply(fontFamilyFallback: const ['NotoNaskhArabic']);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: baseTextTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: _blanc,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: _blanc,
        fontFamily: AppTypography.displayFamily,
        fontFamilyFallback: ['NotoNaskhArabic'],
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      shape: Border(bottom: BorderSide(color: Color(0x995E0B1E), width: 1)),
    ),
    chipTheme: const ChipThemeData(labelStyle: AppTypography.genreFilter),
    cardTheme: CardThemeData(
      color: Color(0xD9100B0D),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF261018),
      contentTextStyle: const TextStyle(color: _blanc),
      actionTextColor: _pink,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0x8878152F)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF160B0F),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xAA78152F)),
      ),
      titleTextStyle: baseTextTheme.titleLarge,
      contentTextStyle: baseTextTheme.bodyMedium,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: _surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: _pink,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: const BorderSide(color: Color(0xAA78152F)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: _surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xAA78152F)),
      ),
      textStyle: baseTextTheme.bodyMedium,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _pink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _wine.withValues(alpha: 0.8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _wine.withValues(alpha: 0.8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _pink, width: 1.5),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      height: 72,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? _pink
              : const Color(0xFF8F8588),
          fontFamily: AppTypography.navigation.fontFamily,
          fontWeight: AppTypography.navigation.fontWeight,
          fontSize: 10,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? _pink
              : const Color(0xFF8F8588),
          size: 22,
        ),
      ),
    ),
  );
}
