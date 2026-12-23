import 'package:material_ui/material_ui.dart';

abstract final class MainScreenTheme {
  static const navigationDivider = Color(0xFF351018);
  static const navigationDecoration = BoxDecoration(
    border: Border(top: BorderSide(color: navigationDivider)),
  );
}
