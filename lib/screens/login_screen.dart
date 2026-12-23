import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../theme/screens/auth_form_screen_theme.dart';
import '../widgets/cinematic_app_bar.dart';
import '../providers/auth_provider.dart';
import '../utils/form_validators.dart';
import '../navigation/auth_navigation.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? initialEmail;

  const LoginScreen({super.key, this.initialEmail});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool masquerMotDePasse = true;
  bool chargement = false;

  @override
  void initState() {
    super.initState();
    emailController.text = widget.initialEmail ?? '';
  }

  Future<void> connexion() async {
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
      await auth.connexion(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!mounted) return;

      openGenreSelectionAfterAuthentication(context);
    } on UserAuthException catch (error) {
      afficherMessage(error.message);
    } on FirebaseAuthException catch (e) {
      String message = 'Adresse e-mail ou mot de passe incorrect.';

      if (e.code == 'network-request-failed') {
        message = 'Vérifiez votre connexion Internet.';
      } else if (e.code == 'too-many-requests') {
        message = 'Trop de tentatives. Réessayez plus tard.';
      }

      afficherMessage(message);
    } on Exception catch (e, stackTrace) {
      debugPrint('Sign-in screen failed: $e\n$stackTrace');
      afficherMessage('Une erreur est survenue.');
    } finally {
      if (mounted) {
        setState(() {
          chargement = false;
        });
      }
    }
  }

  Future<void> motDePasseOublie() async {
    final email = emailController.text.trim();

    if (FormValidators.email(email) != null) {
      afficherMessage('Veuillez saisir une adresse e-mail valide.');
      return;
    }

    setState(() {
      chargement = true;
    });

    try {
      await context.read<AuthProvider>().motDePasseOublie(email);

      afficherMessage(
        'Si un compte existe, un e-mail de réinitialisation sera envoyé.',
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        afficherMessage(
          'Si un compte existe, un e-mail de réinitialisation sera envoyé.',
        );
      } else {
        afficherMessage("Impossible d'envoyer le lien. Réessayez.");
      }
    } on Exception catch (e, stackTrace) {
      debugPrint('Password reset screen failed: $e\n$stackTrace');
      afficherMessage('Une erreur est survenue.');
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

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CinematicAppBar(title: 'Connexion'),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              const Icon(
                Icons.movie_creation_outlined,
                size: 65,
                color: AppTheme.lightBurgundy,
              ),

              const SizedBox(height: 15),

              const Text('IRIS', style: AuthFormScreenTheme.brandTitle),

              const SizedBox(height: 10),

              // Slogan
              const Text(
                'Là où les émotions rencontrent le cinéma.',
                textAlign: TextAlign.center,
                style: AuthFormScreenTheme.tagline,
              ),

              const SizedBox(height: 30),

              // Conteneur du formulaire
              Container(
                constraints: const BoxConstraints(maxWidth: 420),

                padding: const EdgeInsets.all(30),

                decoration: AuthFormScreenTheme.formCard,

                child: Form(
                  key: formKey,

                  child: Column(
                    children: [
                      const Text(
                        'Connexion',
                        style: AuthFormScreenTheme.formTitle,
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Heureux de vous retrouver !',
                        style: AuthFormScreenTheme.supportingText,
                      ),

                      const SizedBox(height: 30),

                      // Adresse e-mail
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textCapitalization: TextCapitalization.none,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
                        maxLength: 254,

                        decoration: const InputDecoration(
                          labelText: 'Adresse e-mail',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                          counterText: '',
                        ),

                        validator: FormValidators.email,
                      ),

                      const SizedBox(height: 20),

                      // Mot de passe
                      TextFormField(
                        controller: passwordController,
                        obscureText: masquerMotDePasse,
                        autofillHints: const [AutofillHints.password],

                        decoration: InputDecoration(
                          labelText: 'Mot de passe',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),

                          suffixIcon: IconButton(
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
                        ),

                        validator: FormValidators.loginPassword,
                      ),

                      // Mot de passe oublié
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: chargement ? null : motDePasseOublie,

                          child: const Text('Mot de passe oublié ?'),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Bouton de connexion
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: chargement ? null : connexion,

                          child: Text(
                            chargement
                                ? 'Veuillez patienter...'
                                : 'Se connecter',
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Divider(),

                      const SizedBox(height: 15),

                      const Text("Vous n'avez pas de compte ?"),

                      // Navigation vers l'inscription
                      TextButton(
                        onPressed: chargement
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SignupScreen(
                                      onOpenLogin: (email) {
                                        Navigator.of(context).pop();
                                        emailController.text = email;
                                      },
                                    ),
                                  ),
                                );
                              },

                        child: const Text('Créer un compte'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Pied de page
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
}
