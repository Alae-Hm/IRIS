import 'package:material_ui/material_ui.dart';

/// Visual constants for the MovieMind player (dark cinematic, burgundy/red).
class PlayerTheme {
  PlayerTheme._();

  static const Color accent = Color(0xFFB3132F);
  static const Color accentFill = Color(0xD9B3132F);
  static const Color accentTint = Color(0x33B3132F);
  static const Color surface = Color(0xF21A0A10);
  static const Duration fade = Duration(milliseconds: 250);

  static const LinearGradient topScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xB3000000), Color(0x00000000)],
  );

  static const LinearGradient bottomScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[Color(0xCC000000), Color(0x00000000)],
  );

  /// Theme applied to popup menus so they match the player.
  static ThemeData popupTheme(ThemeData base) {
    return base.copyWith(
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: accent,
        inactiveTrackColor: Colors.white24,
        thumbColor: Colors.white,
        overlayColor: accentTint,
        trackHeight: 3,
      ),
    );
  }

  /// `MM:SS`, or `HH:MM:SS` when [forceHours] is set or the value is >= 1h.
  static String formatDuration(Duration value, {bool forceHours = false}) {
    final int total = value.isNegative ? 0 : value.inSeconds;
    final int h = total ~/ 3600;
    final int m = (total % 3600) ~/ 60;
    final int s = total % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return (h > 0 || forceHours)
        ? '${two(h)}:${two(m)}:${two(s)}'
        : '${two(m)}:${two(s)}';
  }
}
