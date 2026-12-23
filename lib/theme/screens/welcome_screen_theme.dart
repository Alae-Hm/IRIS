import 'package:material_ui/material_ui.dart';

abstract final class WelcomeScreenTheme {
  static const noir = Color(0xFF080608);
  static const blanc = Color(0xFFF8F3F3);
  static const gris = Color(0xFFBFAEB1);
  static const rouge = Color(0xFFB3132F);
  static const wine = Color(0xFF5E0B1E);
  static const ivory = Color(0xFFF8F0EC);
  static const accent = Color(0xFFFF7186);
  static const burgundy = Color(0xFF76152B);
  static const background = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF080608), Color(0xFF15080D), Color(0xFF080608)],
    ),
  );
  static const rightHalo = BoxDecoration(
    gradient: RadialGradient(
      center: Alignment(0.8, -0.75),
      radius: 1.35,
      colors: [Color(0x444F1024), Colors.transparent],
    ),
  );
  static const exploreButtonLabel = TextStyle(fontSize: 16);
  static const signInButtonLabel = TextStyle(fontSize: 15);
  static const footer = TextStyle(color: Colors.white54, fontSize: 12);
  static const description = TextStyle(color: Colors.white70, height: 1.5);
}
