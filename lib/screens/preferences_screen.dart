import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/movie_catalog.dart';
import '../models/user_preferences.dart';
import '../theme/screens/preferences_screen_theme.dart';
import '../widgets/cinematic_app_bar.dart';

class PreferencesScreen extends StatefulWidget {
  final bool isOnboarding;
  final VoidCallback? onHome;
  final VoidCallback? onBack;

  const PreferencesScreen({
    super.key,
    this.isOnboarding = false,
    this.onHome,
    this.onBack,
  });

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  final formKey = GlobalKey<FormState>();
  late Set<String> selected;

  @override
  void initState() {
    super.initState();
    selected = {...context.read<UserPreferences>().favoriteGenres};
  }

  void toggleGenre(String genre, FormFieldState<Set<String>> field) {
    setState(() {
      if (selected.contains(genre)) {
        selected.remove(genre);
      } else if (selected.length < UserPreferences.requiredGenreCount) {
        selected.add(genre);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Maximum 3 genres : retirez-en un avant d\'en ajouter.',
              ),
            ),
          );
      }
    });
    field.didChange({...selected});
  }

  void save() {
    final isValid = formKey.currentState!.validate();
    if (!isValid) return;

    context.read<UserPreferences>().setFavoriteGenres({...selected});

    if (!widget.isOnboarding) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Préférences enregistrées : recommandations mises '
              'à jour.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prefs = context.watch<UserPreferences>();

    return Scaffold(
      appBar: CinematicAppBar(
        title: widget.isOnboarding ? 'Bienvenue sur IRIS' : 'Préférences',
        onBack: widget.onBack ?? widget.onHome,
        onHome: widget.onHome,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _PreferencesHero(
                selectedCount: selected.length,
                isOnboarding: widget.isOnboarding,
              ),
              const SizedBox(height: 16),
              Form(
                key: formKey,
                child: FormField<Set<String>>(
                  initialValue: {...selected},
                  validator: (_) {
                    if (selected.length != UserPreferences.requiredGenreCount) {
                      return 'Choisissez exactement 3 genres '
                          '(${selected.length}/3 sélectionnés).';
                    }
                    return null;
                  },
                  builder: (field) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _GenreFilmStrip(
                          selected: selected,
                          onGenreTap: (genre) => toggleGenre(genre, field),
                        ),
                        const SizedBox(height: 14),
                        _SelectedGenreSummary(genres: selected),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.local_movies_outlined,
                                    size: 17,
                                    color: PreferencesScreenTheme
                                        .selectedGenreBorder,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      '${selected.length}/${UserPreferences.requiredGenreCount}'
                                      ' genres sélectionnés',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: PreferencesScreenTheme
                                                .detailText,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected.length ==
                                UserPreferences.requiredGenreCount)
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF91D5A5),
                                  size: 19,
                                ),
                              ),
                          ],
                        ),
                        if (field.hasError)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              field.errorText!,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: PreferencesScreenTheme.saveButton,
                child: FilledButton.icon(
                  onPressed: save,
                  icon: const Icon(Icons.local_movies_outlined),
                  label: Text(
                    widget.isOnboarding
                        ? 'Découvrir le catalogue'
                        : 'Enregistrer',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF85142D),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              if (!widget.isOnboarding) ...[
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.history),
                    title: const Text('Historique pris en compte'),
                    subtitle: Text(
                      '${prefs.ratingsCount} film(s) noté(s) • '
                      '${prefs.favoritesCount} favori(s)',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PreferencesHero extends StatelessWidget {
  final int selectedCount;
  final bool isOnboarding;

  const _PreferencesHero({
    required this.selectedCount,
    required this.isOnboarding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: PreferencesScreenTheme.heroCard,
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: PreferencesScreenTheme.reelIcon,
            child: const Icon(
              Icons.movie_filter_outlined,
              color: Colors.white,
              size: 29,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ta signature cinéma',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: PreferencesScreenTheme.detailText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOnboarding
                      ? 'Choisis trois genres pour lancer ton premier film.'
                      : 'Choisis les genres qui donnent le ton à tes découvertes.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: PreferencesScreenTheme.detailText.withValues(
                      alpha: 0.82,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (
                      var index = 0;
                      index < UserPreferences.requiredGenreCount;
                      index++
                    )
                      Container(
                        width: 28,
                        height: 4,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          color: index < selectedCount
                              ? PreferencesScreenTheme.selectedGenreBorder
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    const SizedBox(width: 6),
                    Text(
                      '$selectedCount/${UserPreferences.requiredGenreCount}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: PreferencesScreenTheme.detailText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenreFilmStrip extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String> onGenreTap;

  const _GenreFilmStrip({required this.selected, required this.onGenreTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: PreferencesScreenTheme.filmStripFrame,
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, right: 0, child: _PerforationRail()),
          Positioned(bottom: 0, left: 0, right: 0, child: _PerforationRail()),
          ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 27),
            scrollDirection: Axis.horizontal,
            itemCount: MovieCatalog.allGenres.length,
            separatorBuilder: (_, _) => const SizedBox(width: 11),
            itemBuilder: (context, index) {
              final genre = MovieCatalog.allGenres[index];
              final isSelected = selected.contains(genre);
              return SizedBox(
                width: 148,
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: genre,
                  child: InkWell(
                    key: ValueKey('preference-genre-$genre'),
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => onGenreTap(genre),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      decoration: PreferencesScreenTheme.genreCard(isSelected),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                PreferencesScreenTheme.genreIcons[index],
                                size: 22,
                                color: isSelected
                                    ? PreferencesScreenTheme.selectedGenreBorder
                                    : const Color(0xFFD8B8BF),
                              ),
                              const Spacer(),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: PreferencesScreenTheme
                                      .selectedGenreBorder,
                                  size: 18,
                                ),
                            ],
                          ),
                          Text(
                            genre,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: PreferencesScreenTheme.genreLabel,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PerforationRail extends StatelessWidget {
  const _PerforationRail();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 17,
      child: ColoredBox(
        color: PreferencesScreenTheme.strip,
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var index = 0; index < constraints.maxWidth ~/ 25; index++)
                Container(
                  width: 13,
                  height: 8,
                  decoration: PreferencesScreenTheme.perforation,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedGenreSummary extends StatelessWidget {
  final Set<String> genres;

  const _SelectedGenreSummary({required this.genres});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: PreferencesScreenTheme.selectedSummary,
      child: Row(
        children: [
          const Icon(
            Icons.movie_creation_outlined,
            color: PreferencesScreenTheme.selectedGenreBorder,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              genres.isEmpty
                  ? 'Ta sélection apparaîtra ici.'
                  : genres.join('  ·  '),
              style: PreferencesScreenTheme.genreLabel,
            ),
          ),
        ],
      ),
    );
  }
}
