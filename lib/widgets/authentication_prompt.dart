import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';

bool requireSignedInAccount(BuildContext context) {
  if (context.read<AuthProvider>().isSignedIn) return true;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: const Text('Connectez-vous pour enregistrer vos films.'),
        action: SnackBarAction(
          label: 'Connexion',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
            );
          },
        ),
      ),
    );
  return false;
}
