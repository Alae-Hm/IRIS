
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/cinematic_app_bar.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color burgundy = Color(0xFF800020);
  static const Color lightBurgundy = Color(0xFFB75A74);

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: const CinematicAppBar(
        title: 'À propos',
      ),

      body: Stack(
        fit: StackFit.expand,

        children: [

          // Halo bordeaux à gauche
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-1.15, 0.1),
                radius: 0.65,
                colors: [
                  Color(0xFF650B25),
                  Color(0xFF300611),
                  Color(0x00000000),
                ],
                stops: [0.0, 0.40, 1.0],
              ),
            ),
          ),

          // Halo bordeaux à droite
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(1.15, 0.1),
                radius: 0.65,
                colors: [
                  Color(0xFF650B25),
                  Color(0xFF300611),
                  Color(0x00000000),
                ],
                stops: [0.0, 0.40, 1.0],
              ),
            ),
          ),

          // Contenu principal
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: mobile ? 24 : 40,
              vertical: 40,
            ),

            child: Center(
              child: Container(
                constraints: const BoxConstraints(
                  maxWidth: 650,
                ),

                child: Column(
                  children: [

                    // Nom IRIS avec le même dégradé
                    // que la page Welcome
                    ShaderMask(
                      blendMode: BlendMode.srcIn,

                      shaderCallback: (bounds) {
                        return const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            Colors.white,
                            Color(0xFFB75A74),
                          ],
                          stops: [0.0, 0.65, 1.0],
                        ).createShader(bounds);
                      },

                      child: Text(
                        'IRIS',
                        textAlign: TextAlign.center,

                        style: GoogleFonts.outfit(
                          fontSize: mobile ? 58 : 78,
                          fontWeight: FontWeight.w800,
                          letterSpacing: mobile ? 10 : 14,
                          height: 1.1,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Trait décoratif avec le diaphragme
                    SizedBox(
                      width: mobile ? 190 : 240,
                      height: 26,

                      child: CustomPaint(
                        painter: _IrisDecorationPainter(),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Slogan
                    Text(
                      'Là où les émotions rencontrent le cinéma.',
                      textAlign: TextAlign.center,

                      style: GoogleFonts.outfit(
                        fontSize: mobile ? 15 : 18,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 0.4,
                        color: const Color(0xFFE5D8DC),
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 45),

                    // Titre de présentation
                    Text(
                      'Et si chaque émotion avait son film ?',
                      textAlign: TextAlign.center,

                      style: GoogleFonts.outfit(
                        fontSize: mobile ? 21 : 26,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Description de IRIS
                    Text(
                      'IRIS est une plateforme de recommandation '
                      'cinématographique qui associe intelligence '
                      'artificielle et préférences personnelles pour '
                      'vous aider à découvrir les films qui vous ressemblent.',

                      textAlign: TextAlign.center,

                      style: GoogleFonts.outfit(
                        fontSize: mobile ? 15 : 17,
                        fontWeight: FontWeight.w300,
                        color: const Color(0xFFD1C4C8),
                        height: 1.8,
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Les trois icônes
                    const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceEvenly,

                      children: [

                        Icon(
                          Icons.favorite_border,
                          size: 34,
                          color: lightBurgundy,
                        ),

                        Icon(
                          Icons.psychology_outlined,
                          size: 34,
                          color: lightBurgundy,
                        ),

                        Icon(
                          Icons.movie_outlined,
                          size: 34,
                          color: lightBurgundy,
                        ),
                      ],
                    ),

                    

                    

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==============================================
// TRAIT DÉCORATIF ET DIAPHRAGME DE CAMÉRA
// ==============================================

class _IrisDecorationPainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {

    final centre = Offset(
      size.width / 2,
      size.height / 2,
    );

    const rayon = 10.0;

    // Style du trait
    final trait = Paint()
      ..color = const Color(0xFF9B2345)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // Partie gauche
    final gauche = Path()
      ..moveTo(0, centre.dy - 4)
      ..lineTo(size.width * 0.25, centre.dy - 4)
      ..lineTo(size.width * 0.30, centre.dy)
      ..lineTo(centre.dx - rayon - 3, centre.dy);

    canvas.drawPath(gauche, trait);

    // Partie droite
    final droite = Path()
      ..moveTo(centre.dx + rayon + 3, centre.dy)
      ..lineTo(size.width * 0.70, centre.dy)
      ..lineTo(size.width * 0.75, centre.dy - 4)
      ..lineTo(size.width, centre.dy - 4);

    canvas.drawPath(droite, trait);

    // Fond noir du diaphragme
    canvas.drawCircle(
      centre,
      rayon,
      Paint()..color = Colors.black,
    );

    // Contour du diaphragme
    canvas.drawCircle(
      centre,
      rayon,

      Paint()
        ..color = const Color(0xFFB75A74)
        ..strokeWidth = 0.9
        ..style = PaintingStyle.stroke,
    );

    // Six lamelles de l'iris
    final lamelle = Paint()
      ..color = const Color(0xFFB75A74)
      ..style = PaintingStyle.fill;

    final separation = Paint()
      ..color = Colors.black
      ..strokeWidth = 0.65
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 6; i++) {

      canvas.save();

      canvas.translate(
        centre.dx,
        centre.dy,
      );

      canvas.rotate(i * math.pi / 3);

      final forme = Path()
        ..moveTo(0, -9)
        ..arcTo(
          Rect.fromCircle(
            center: Offset.zero,
            radius: 9,
          ),
          -math.pi / 2,
          math.pi / 3,
          false,
        )
        ..lineTo(3.2, 1.9)
        ..lineTo(-3.1, -8.4)
        ..close();

      canvas.drawPath(forme, lamelle);
      canvas.drawPath(forme, separation);

      canvas.restore();
    }

    // Ouverture centrale du diaphragme
    final ouverture = Path();

    for (int i = 0; i < 6; i++) {

      final angle = i * math.pi / 3 - math.pi / 2;

      final x = centre.dx + 3.6 * math.cos(angle);
      final y = centre.dy + 3.6 * math.sin(angle);

      if (i == 0) {
        ouverture.moveTo(x, y);
      } else {
        ouverture.lineTo(x, y);
      }
    }

    ouverture.close();

    canvas.drawPath(
      ouverture,
      Paint()..color = Colors.black,
    );
  }

  @override
  bool shouldRepaint(
    covariant _IrisDecorationPainter oldDelegate,
  ) {
    return false;
  }
}
