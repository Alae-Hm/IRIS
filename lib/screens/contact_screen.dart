
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/form_validators.dart';
import '../widgets/cinematic_app_bar.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {

  static const Color burgundy = Color(0xFF800020);
  static const Color lightBurgundy = Color(0xFFB75A74);

  final formKey = GlobalKey<FormState>();

  final nomController = TextEditingController();
  final emailController = TextEditingController();
  final sujetController = TextEditingController();
  final messageController = TextEditingController();

  bool chargement = false;

  Future<void> envoyerMessage() async {

    if (!formKey.currentState!.validate() || chargement) {
      return;
    }

    setState(() {
      chargement = true;
    });

    try {

      final document = await FirebaseFirestore.instance
    .collection('messages')
    .add({
  'nom': nomController.text.trim(),
  'email': emailController.text.trim(),
  'sujet': sujetController.text.trim(),
  'message': messageController.text.trim(),
  'date': FieldValue.serverTimestamp(),
});

debugPrint('Message enregistré avec succès');
debugPrint('Document Firestore : ${document.path}');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Votre message a été envoyé avec succès.',
          ),
          backgroundColor: burgundy,
        ),
      );

      nomController.clear();
      emailController.clear();
      sujetController.clear();
      messageController.clear();

    } on FirebaseException catch (error, stackTrace) {

      debugPrint(
        'Contact message submission failed: '
        '$error\n$stackTrace',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Impossible d'envoyer le message. "
            'Vérifiez la configuration Firebase et réessayez.',
          ),
          backgroundColor: burgundy,
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          chargement = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nomController.dispose();
    emailController.dispose();
    sujetController.dispose();
    messageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final mobile = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: const CinematicAppBar(
        title: 'Contact',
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

          SingleChildScrollView(

            padding: EdgeInsets.symmetric(
              horizontal: mobile ? 20 : 40,
              vertical: 35,
            ),

            child: Center(
              child: Container(

                constraints: const BoxConstraints(
                  maxWidth: 500,
                ),

                child: Column(
                  children: [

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

                    SizedBox(
                      width: mobile ? 190 : 240,
                      height: 26,

                      child: CustomPaint(
                        painter: _IrisDecorationPainter(),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      'Contactez-nous',
                      textAlign: TextAlign.center,

                      style: GoogleFonts.outfit(
                        fontSize: mobile ? 25 : 30,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Introduction
                    Text(
                      'Une question, une suggestion ?\n'
                      'Nous sommes à votre écoute.',

                      textAlign: TextAlign.center,

                      style: GoogleFonts.outfit(
                        fontSize: mobile ? 14 : 16,
                        fontWeight: FontWeight.w300,
                        color: const Color(0xFFD1C4C8),
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 30),

                    Container(

                      padding: EdgeInsets.all(
                        mobile ? 18 : 25,
                      ),

                      decoration: BoxDecoration(
                        color: const Color(0xFF0D080A),

                        borderRadius:
                            BorderRadius.circular(12),

                        border: Border.all(
                          color: const Color(0xFF582034),
                          width: 1,
                        ),
                      ),

                      child: Form(
                        key: formKey,

                        child: Column(
                          children: [

                            champTexte(
                              'Nom complet',
                              Icons.person_outline,
                              nomController,
                              limite: 80,
                            ),

                            const SizedBox(height: 20),

                            champTexte(
                              'Adresse e-mail',
                              Icons.email_outlined,
                              emailController,
                              email: true,
                              limite: 254,
                            ),

                            const SizedBox(height: 20),

                            champTexte(
                              'Sujet',
                              Icons.subject,
                              sujetController,
                              limite: 120,
                            ),

                            const SizedBox(height: 20),

                            champTexte(
                              'Votre message',
                              Icons.message_outlined,
                              messageController,
                              lignes: 5,
                              limite: 2000,
                            ),

                            const SizedBox(height: 28),

                            // Bouton envoyer
                            SizedBox(
                              width: double.infinity,
                              height: 50,

                              child: FilledButton(
                                onPressed: chargement
                                    ? null
                                    : envoyerMessage,

                                style: FilledButton.styleFrom(
                                  backgroundColor: burgundy,
                                  foregroundColor: Colors.white,

                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(7),
                                  ),
                                ),

                                child: chargement

                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,

                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )

                                    : Text(
                                        'Envoyer le message',

                                        style: GoogleFonts.outfit(
                                          fontSize: 15,
                                          fontWeight:
                                              FontWeight.w500,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget champTexte(
    String titre,
    IconData icone,
    TextEditingController controller, {

    int lignes = 1,
    bool email = false,
    required int limite,

  }) {

    return TextFormField(
      controller: controller,
      maxLines: lignes,
      maxLength: limite,
      enabled: !chargement,

      keyboardType: email
          ? TextInputType.emailAddress
          : lignes > 1
              ? TextInputType.multiline
              : TextInputType.text,

      textCapitalization: email
          ? TextCapitalization.none
          : TextCapitalization.sentences,

      autocorrect: !email,

      cursorColor: lightBurgundy,

      style: GoogleFonts.outfit(
        color: Colors.white,
        fontSize: 15,
      ),

      decoration: InputDecoration(

        labelText: titre,

        labelStyle: GoogleFonts.outfit(
          color: const Color(0xFFC9ADB6),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),

        floatingLabelStyle: GoogleFonts.outfit(
          color: lightBurgundy,
          fontSize: 14,
        ),

        prefixIcon: Icon(
          icone,
          color: lightBurgundy,
          size: 21,
        ),

        filled: true,
        fillColor: const Color(0xFF080507),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),

          borderSide: const BorderSide(
            color: Color(0xFF582034),
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),

          borderSide: const BorderSide(
            color: Color(0xFF582034),
            width: 0.9,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),

          borderSide: const BorderSide(
            color: lightBurgundy,
            width: 1.2,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),

          borderSide: const BorderSide(
            color: Color(0xFFD65A70),
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),

          borderSide: const BorderSide(
            color: Color(0xFFD65A70),
            width: 1.2,
          ),
        ),

        counterText: '',
      ),

      validator: (value) {

        if (email) {
          return FormValidators.email(value);
        }

        if (titre == 'Nom complet') {
          return FormValidators.name(value);
        }

        return FormValidators.requiredText(
          value,
          label: titre.toLowerCase(),
          minLength: lignes > 1 ? 10 : 3,
          maxLength: limite,
        );
      },
    );
  }
}

class _IrisDecorationPainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {

    final centre = Offset(
      size.width / 2,
      size.height / 2,
    );

    const rayon = 10.0;

    final trait = Paint()
      ..color = const Color(0xFF9B2345)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final gauche = Path()
      ..moveTo(0, centre.dy - 4)
      ..lineTo(size.width * 0.25, centre.dy - 4)
      ..lineTo(size.width * 0.30, centre.dy)
      ..lineTo(centre.dx - rayon - 3, centre.dy);

    canvas.drawPath(gauche, trait);

    final droite = Path()
      ..moveTo(centre.dx + rayon + 3, centre.dy)
      ..lineTo(size.width * 0.70, centre.dy)
      ..lineTo(size.width * 0.75, centre.dy - 4)
      ..lineTo(size.width, centre.dy - 4);

    canvas.drawPath(droite, trait);

    canvas.drawCircle(
      centre,
      rayon,
      Paint()..color = Colors.black,
    );

    canvas.drawCircle(
      centre,
      rayon,

      Paint()
        ..color = const Color(0xFFB75A74)
        ..strokeWidth = 0.9
        ..style = PaintingStyle.stroke,
    );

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
