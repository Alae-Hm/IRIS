import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/movie_catalog.dart';
import '../models/user_preferences.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../theme/screens/questionnaire_screen_theme.dart';
import '../theme/screens/welcome_screen_theme.dart';
import '../widgets/cinematic_app_bar.dart';

class QuestionnaireScreen extends StatefulWidget {
  final VoidCallback? onCompleted;

  const QuestionnaireScreen({super.key, this.onCompleted});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final Set<String> genresSelectionnes = {};
  bool chargement = false;

  void selectionner(String genre) {
    setState(() {
      if (genresSelectionnes.contains(genre)) {
        genresSelectionnes.remove(genre);
      } else if (genresSelectionnes.length <
          UserPreferences.requiredGenreCount) {
        genresSelectionnes.add(genre);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Choisissez exactement trois genres pour continuer.',
              ),
            ),
          );
      }
    });
  }

  Future<void> continuer() async {
    if (genresSelectionnes.length != UserPreferences.requiredGenreCount ||
        chargement) {
      return;
    }

    setState(() => chargement = true);
    try {
      await context.read<AuthProvider>().enregistrerGenres(
        genresSelectionnes.toList(),
      );
      if (!mounted) return;

      context.read<UserPreferences>().setFavoriteGenres(genresSelectionnes);
      widget.onCompleted?.call();
    } on UserAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: AppTheme.burgundy,
          ),
        );
    } finally {
      if (mounted) setState(() => chargement = false);
    }
  }

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final savedGenres = auth.isSignedIn && auth.preferredGenres.length == 3
        ? auth.preferredGenres.toSet()
        : context.read<UserPreferences>().favoriteGenres;
    genresSelectionnes.addAll(savedGenres);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: QuestionnaireScreenTheme.background,
      child: DecoratedBox(
        decoration: WelcomeScreenTheme.rightHalo,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const CinematicAppBar(title: 'Explorer les genres'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 752),
                child: Column(
                  children: [
                    Text(
                      'Quels sont tes genres de films préférés ?',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: WelcomeScreenTheme.ivory,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Choisis exactement trois genres pour personnaliser '
                      'tes recommandations.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: WelcomeScreenTheme.description.color,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final genre in MovieCatalog.allGenres)
                          _genreCard(genre),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '${genresSelectionnes.length}/'
                      '${UserPreferences.requiredGenreCount} genres sélectionnés',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: WelcomeScreenTheme.ivory,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: WelcomeScreenTheme.burgundy,
                            foregroundColor: WelcomeScreenTheme.ivory,
                            minimumSize: const Size(0, 54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed:
                              genresSelectionnes.length ==
                                      UserPreferences.requiredGenreCount &&
                                  !chargement
                              ? continuer
                              : null,
                          icon: chargement
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.arrow_forward),
                          label: Text(
                            chargement
                                ? 'Enregistrement...'
                                : 'Découvrir le catalogue',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _genreCard(String genre) {
    final selected = genresSelectionnes.contains(genre);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: chargement ? null : () => selectionner(genre),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 150,
          height: 96,
          padding: const EdgeInsets.all(12),
          decoration: QuestionnaireScreenTheme.genreCard(selected),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (selected)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.check_circle,
                    size: 14,
                    color: WelcomeScreenTheme.ivory,
                  ),
                ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    QuestionnaireScreenTheme.genreIcon(genre),
                    color: selected
                        ? WelcomeScreenTheme.ivory
                        : WelcomeScreenTheme.accent,
                    size: 26,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    genre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: QuestionnaireScreenTheme.genreLabel(selected),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
