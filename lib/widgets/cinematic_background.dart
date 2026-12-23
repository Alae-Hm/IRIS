import 'package:material_ui/material_ui.dart';

class CinematicBackground extends StatelessWidget {
  const CinematicBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF18070D), Color(0xFF0D0609), Color(0xFF030303)],
            stops: [0, 0.48, 1],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: const Alignment(1.15, -0.9),
              child: FractionallySizedBox(
                widthFactor: 0.9,
                heightFactor: 0.65,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF8F1530).withValues(alpha: 0.28),
                        const Color(0xFF5E0B1E).withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(-1.1, 0.9),
              child: FractionallySizedBox(
                widthFactor: 0.75,
                heightFactor: 0.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF5E0B1E).withValues(alpha: 0.18),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
