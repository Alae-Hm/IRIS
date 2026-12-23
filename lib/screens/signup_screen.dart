import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../theme/screens/auth_form_screen_theme.dart';
import '../widgets/cinematic_app_bar.dart';
import '../providers/auth_provider.dart';
import '../utils/form_validators.dart';
import '../navigation/auth_navigation.dart';

class SignupScreen extends StatefulWidget {
  final ValueChanged<String>? onOpenLogin;

  const SignupScreen({super.key, this.onOpenLogin});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final formKey = GlobalKey<FormState>();

  final nomController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmationController = TextEditingController();

  bool masquerMotDePasse = true;
  bool masquerConfirmation = true;
  bool chargement = false;

  // Inscription avec Firebase
  Future<void> inscription() async {
    final auth = context.read<AuthProvider>();
    if (auth.isSignedIn) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (!(formKey.currentState?.validate() ?? false)) return;

    setState(() {
      chargement = true;
    });

    try {
      await auth.inscription(
        nomController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );

      if (!mounted) return;

      openGenreSelectionAfterAuthentication(context);
    } on UserAuthException catch (error) {
      afficherMessage(error.message);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        afficherCompteExistant();
        return;
      } else if (e.code == 'invalid-email') {
        afficherMessage('Saisissez une adresse e-mail valide.');
      } else if (e.code == 'weak-password') {
        afficherMessage('Choisissez un mot de passe plus sûr.');
      } else if (e.code == 'network-request-failed') {
        afficherMessage('Vérifiez votre connexion Internet.');
      } else {
        afficherMessage("Impossible de créer le compte. Réessayez.");
      }
    } on Exception catch (e, stackTrace) {
      debugPrint('Sign-up screen failed: $e\n$stackTrace');
      afficherMessage("Une erreur est survenue lors de l'inscription.");
    } finally {
      if (mounted) {
        setState(() {
          chargement = false;
        });
      }
    }
  }

  // Afficher un message
  void afficherMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.burgundy),
    );
  }

  void afficherCompteExistant() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Cette adresse possède déjà un compte. Connectez-vous plutôt.',
          ),
          action: SnackBarAction(
            label: 'Se connecter',
            onPressed: ouvrirConnexion,
          ),
        ),
      );
  }

  void ouvrirConnexion() {
    if (!mounted) return;
    final openLogin = widget.onOpenLogin;
    if (openLogin == null) {
      Navigator.of(context).maybePop();
      return;
    }
    openLogin(emailController.text.trim());
  }

  @override
  void dispose() {
    nomController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CinematicAppBar(title: 'Créer un compte'),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: Column(
            children: [
              const Icon(
                Icons.movie_creation_outlined,
                size: 65,
                color: AppTheme.lightBurgundy,
              ),

              const SizedBox(height: 15),

              const Text('IRIS', style: AuthFormScreenTheme.brandTitle),

              const SizedBox(height: 10),

              const Text(
                'Là où les émotions rencontrent le cinéma.',
                textAlign: TextAlign.center,
                style: AuthFormScreenTheme.tagline,
              ),

              const SizedBox(height: 30),

              Container(
                constraints: const BoxConstraints(maxWidth: 420),

                padding: const EdgeInsets.all(30),

                decoration: AuthFormScreenTheme.formCard,

                child: Form(
                  key: formKey,

                  child: Column(
                    children: [
                      const Text(
                        'Créer un compte',
                        style: AuthFormScreenTheme.formTitle,
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Votre aventure cinématographique commence ici.',
                        textAlign: TextAlign.center,
                        style: AuthFormScreenTheme.supportingText,
                      ),

                      const SizedBox(height: 30),

                      // Nom complet
                      champTexte(
                        controller: nomController,
                        titre: 'Nom complet',
                        icone: Icons.person_outline,
                        validation: FormValidators.name,
                        maxLength: 80,
                      ),

                      const SizedBox(height: 20),

                      // Adresse e-mail
                      champTexte(
                        controller: emailController,
                        titre: 'Adresse e-mail',
                        icone: Icons.email_outlined,
                        clavier: TextInputType.emailAddress,
                        validation: FormValidators.email,
                        maxLength: 254,
                      ),

                      const SizedBox(height: 20),

                      // Mot de passe
                      champTexte(
                        controller: passwordController,
                        titre: 'Mot de passe',
                        icone: Icons.lock_outline,
                        masquer: masquerMotDePasse,
                        aide:
                            '10 caractères minimum, avec majuscule, minuscule, '
                            'chiffre et symbole.',

                        suffixe: IconButton(
                          icon: Icon(
                            masquerMotDePasse
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              masquerMotDePasse = !masquerMotDePasse;
                            });
                          },
                        ),

                        validation: FormValidators.strongPassword,
                      ),

                      const SizedBox(height: 20),

                      // Confirmation du mot de passe
                      champTexte(
                        controller: confirmationController,
                        titre: 'Confirmer le mot de passe',
                        icone: Icons.lock_outline,
                        masquer: masquerConfirmation,

                        suffixe: IconButton(
                          icon: Icon(
                            masquerConfirmation
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              masquerConfirmation = !masquerConfirmation;
                            });
                          },
                        ),

                        validation: (value) => FormValidators.confirmPassword(
                          value,
                          passwordController.text,
                        ),
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: chargement ? null : inscription,

                          child: Text(
                            chargement
                                ? 'Inscription en cours...'
                                : "S'inscrire",
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Divider(),

                      const SizedBox(height: 15),

                      const Text('Vous avez déjà un compte ?'),

                      TextButton(
                        onPressed: chargement ? null : ouvrirConnexion,
                        child: const Text('Se connecter'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'IRIS · Votre prochain film commence ici',
                textAlign: TextAlign.center,
                style: AuthFormScreenTheme.footer,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Méthode réutilisable pour les champs
  Widget champTexte({
    required TextEditingController controller,
    required String titre,
    required IconData icone,
    required String? Function(String?) validation,
    bool masquer = false,
    Widget? suffixe,
    TextInputType clavier = TextInputType.text,
    String? aide,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: masquer,
      keyboardType: clavier,
      autocorrect: clavier != TextInputType.emailAddress,
      maxLength: maxLength,
      validator: validation,

      decoration: InputDecoration(
        labelText: titre,
        prefixIcon: Icon(icone),
        suffixIcon: suffixe,
        helperText: aide,
        border: const OutlineInputBorder(),
        counterText: maxLength == null ? null : '',
      ),
    );
  }
}
