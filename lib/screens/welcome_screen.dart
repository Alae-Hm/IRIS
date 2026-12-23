import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/auth_provider.dart';
import '../widgets/curtain_animation.dart';

import 'about_screen.dart';
import 'contact_screen.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final VoidCallback onExplore;
  final String? firebaseUnavailableMessage;

  const WelcomeScreen({
    super.key,
    required this.onExplore,
    this.firebaseUnavailableMessage,
  });

  static const Color burgundy = Color(0xFF800020);
  static const Color lightBurgundy = Color(0xFFB75A74);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final progress = CurtainIntroScope.progressOf(context);

    final mobile = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      backgroundColor: Colors.black,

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

          SafeArea(
            child: Column(
              children: [

                // Barre de navigation
                _apparition(
                  progress: progress,
                  debut: 0.65,
                  fin: 0.95,
                  child: _navigation(context, mobile),
                ),

                // Contenu principal
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile ? 24 : 40,
                          vertical: 30,
                        ),

                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.max(
                              0.0,
                              constraints.maxHeight - 60,
                            ),
                          ),

                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 650,
                              ),

                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [

                                  // BIENVENUE
                                  _apparition(
                                    progress: progress,
                                    debut: 0.25,
                                    fin: 0.65,

                                    child: Text(
                                      'BIENVENUE',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.outfit(
                                        fontSize: mobile ? 12 : 14,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: 6,
                                        color: const Color(0xFFC9ADB6),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Nom IRIS
                                  _apparition(
                                    progress: progress,
                                    debut: 0.30,
                                    fin: 0.75,

                                    child: ShaderMask(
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
                                  ),

                                  const SizedBox(height: 8),

                                  // Trait décoratif avec iris de caméra
                                  _apparition(
                                    progress: progress,
                                    debut: 0.40,
                                    fin: 0.80,

                                    child: SizedBox(
                                      width: mobile ? 190 : 240,
                                      height: 26,

                                      child: CustomPaint(
                                        painter: _IrisDecorationPainter(),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 22),

                                  // Slogan
                                  _apparition(
                                    progress: progress,
                                    debut: 0.50,
                                    fin: 0.85,

                                    child: Text(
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
                                  ),

                                  const SizedBox(height: 38),

                                  // Boutons principaux
                                  _apparition(
                                    progress: progress,
                                    debut: 0.70,
                                    fin: 1.0,

                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 16,
                                      runSpacing: 14,

                                      children: [

                                        // Explorer / Accueil
                                        _boutonPrincipal(
                                          texte: auth.estConnecte
                                              ? "Accéder à l'accueil"
                                              : 'Explorer sans compte',

                                          onPressed: onExplore,
                                          mobile: mobile,
                                        ),

                                        // Connexion / Déconnexion
                                        if (auth.firebaseAvailable)
                                          _boutonSecondaire(
                                            texte: auth.estConnecte
                                                ? 'Se déconnecter'
                                                : 'Se connecter',

                                            mobile: mobile,

                                            onPressed: () {
                                              if (auth.estConnecte) {
                                                auth.deconnexion();
                                              } else {
                                                _ouvrirPage(
                                                  context,
                                                  const LoginScreen(),
                                                );
                                              }
                                            },
                                          ),
                                      ],
                                    ),
                                  ),

                                  // Message uniquement si Firebase
                                  // est indisponible
                                  if (firebaseUnavailableMessage != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 20,
                                      ),

                                      child: Text(
                                        firebaseUnavailableMessage!,
                                        textAlign: TextAlign.center,

                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BARRE DE NAVIGATION
  // ==========================================

  Widget _navigation(BuildContext context, bool mobile) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 16 : 45,
      ),

      child: Column(
        children: [

          SizedBox(
            height: mobile ? 70 : 85,

            child: Row(
              children: [

                // Petit nom IRIS
                Text(
                  'IRIS',
                  style: GoogleFonts.outfit(
                    fontSize: mobile ? 23 : 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                    color: Colors.white,
                  ),
                ),

                const Spacer(),

                // À propos
                _boutonNavigation(
                  icone: Icons.info_outline,
                  tooltip: 'À propos',

                  onPressed: () {
                    _ouvrirPage(
                      context,
                      const AboutScreen(),
                    );
                  },
                ),

                SizedBox(width: mobile ? 8 : 14),

                // Contact
                _boutonNavigation(
                  icone: Icons.mail_outline,
                  tooltip: 'Contactez-nous',

                  onPressed: () {
                    _ouvrirPage(
                      context,
                      const ContactScreen(),
                    );
                  },
                ),
              ],
            ),
          ),

          // Ligne fine sous la navigation
          Container(
            height: 1,

            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0xFF580B22),
                  Color(0xFF580B22),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BOUTONS À PROPOS ET CONTACT
  // ==========================================

  Widget _boutonNavigation({
    required IconData icone,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 44,
        height: 44,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.transparent,
            padding: EdgeInsets.zero,
            side: const BorderSide(
              color: Color(0xFF87324B),
              width: 0.9,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Icon(icone, size: 21),
        ),
      ),
    );
  }

  // ==========================================
  // BOUTON PRINCIPAL
  // ==========================================

  Widget _boutonPrincipal({
    required String texte,
    required VoidCallback onPressed,
    required bool mobile,
  }) {
    return SizedBox(
      width: mobile ? 240 : 210,
      height: 50,

      child: FilledButton(
        onPressed: onPressed,

        style: FilledButton.styleFrom(
          backgroundColor: burgundy,
          foregroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(7),
          ),
        ),

        child: Text(
          texte,
          textAlign: TextAlign.center,

          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // BOUTON SECONDAIRE
  // ==========================================

  Widget _boutonSecondaire({
    required String texte,
    required VoidCallback onPressed,
    required bool mobile,
  }) {
    return SizedBox(
      width: mobile ? 240 : 210,
      height: 50,

      child: OutlinedButton(
        onPressed: onPressed,

        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.black,

          side: const BorderSide(
            color: burgundy,
            width: 1,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(7),
          ),
        ),

        child: Text(
          texte,
          textAlign: TextAlign.center,

          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // ANIMATION PENDANT L'OUVERTURE DES RIDEAUX
  // ==========================================

  Widget _apparition({
    required double progress,
    required double debut,
    required double fin,
    required Widget child,
  }) {
    final valeur = CurtainIntroScope.phase(
      progress,
      debut,
      fin,
    );

    final animation = Curves.easeOutCubic.transform(valeur);

    return IgnorePointer(
      ignoring: valeur < 1,

      child: Opacity(
        opacity: animation,

        child: Transform.translate(
          offset: Offset(
            0,
            12 * (1 - animation),
          ),

          child: child,
        ),
      ),
    );
  }

  // ==========================================
  // NAVIGATION ENTRE LES PAGES
  // ==========================================

  void _ouvrirPage(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => page,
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

    // Partie gauche du trait
    final gauche = Path()
      ..moveTo(0, centre.dy - 4)
      ..lineTo(size.width * 0.25, centre.dy - 4)
      ..lineTo(size.width * 0.30, centre.dy)
      ..lineTo(centre.dx - rayon - 3, centre.dy);

    canvas.drawPath(gauche, trait);

    // Partie droite du trait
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
