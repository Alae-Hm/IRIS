import 'package:material_ui/material_ui.dart';

import '../screens/questionnaire_screen.dart';

void openGenreSelectionAfterAuthentication(BuildContext context) {
  final navigator = Navigator.of(context);
  navigator.pushAndRemoveUntil<void>(
    MaterialPageRoute<void>(
      builder: (_) => QuestionnaireScreen(
        onCompleted: () {
          if (navigator.mounted) {
            navigator.popUntil((route) => route.isFirst);
          }
        },
      ),
    ),
    (route) => route.isFirst,
  );
}
