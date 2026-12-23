import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/movie_catalog.dart';
import '../data/movie_filters.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_dropdown.dart';
import '../widgets/cinematic_app_bar.dart';
import '../widgets/movie_card.dart';

class CatalogScreen extends StatefulWidget {
  final String? initialGenre;
  final VoidCallback? onHome;

  const CatalogScreen({super.key, this.initialGenre, this.onHome});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController searchController = TextEditingController();

  String query = '';
  String? selectedGenre;
  DurationFilter durationFilter = DurationFilter.all;
  YearFilter yearFilter = YearFilter.all;
  SortOption sortOption = SortOption.titleAsc;

  @override
  void initState() {
    super.initState();
    selectedGenre = widget.initialGenre;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool get hasActiveCriteria =>
      query.trim().isNotEmpty ||
      selectedGenre != null ||
      durationFilter != DurationFilter.all ||
      yearFilter != YearFilter.all;

  void resetFilters() {
    setState(() {
      searchController.clear();
      query = '';
      selectedGenre = null;
      durationFilter = DurationFilter.all;
      yearFilter = YearFilter.all;
      sortOption = SortOption.titleAsc;
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<MovieCatalog>();
    final results = filterMovies(
      catalog.all,
      query: query,
      genre: selectedGenre,
      duration: durationFilter,
      year: yearFilter,
      sort: sortOption,
    );

    return Scaffold(
      appBar: CinematicAppBar(
        title: 'Catalogue',
        onBack: widget.onHome,
        onHome: widget.onHome,
        actions: [
          if (hasActiveCriteria)
            IconButton(
              tooltip: 'Réinitialiser',
              icon: const Icon(Icons.filter_alt_off),
              onPressed: resetFilters,
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1500),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      labelText: 'Rechercher un titre ou un genre',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Effacer',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  searchController.clear();
                                  query = '';
                                });
                              },
                            ),
                    ),
                    onChanged: (value) => setState(() => query = value),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: ExpansionTile(
                      title: const Text('Filtres et tri'),
                      leading: const Icon(Icons.tune),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildGenreChip(
                                label: 'Tous les genres',
                                selected: selectedGenre == null,
                                icon: Icons.local_movies_outlined,
                                onSelected: () =>
                                    setState(() => selectedGenre = null),
                              ),
                              for (final genre in MovieCatalog.allGenres)
                                _buildGenreChip(
                                  label: genre,
                                  selected: selectedGenre == genre,
                                  icon: _genreIcon(genre),
                                  onSelected: () => setState(
                                    () => selectedGenre = selectedGenre == genre
                                        ? null
                                        : genre,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 420) {
                              return Column(
                                children: [
                                  FilterDropdown<DurationFilter>(
                                    label: 'Durée',
                                    value: durationFilter,
                                    options: DurationFilter.values,
                                    labelOf: (filter) => filter.label,
                                    onChanged: (value) =>
                                        setState(() => durationFilter = value),
                                  ),
                                  const SizedBox(height: 8),
                                  FilterDropdown<YearFilter>(
                                    label: 'Année',
                                    value: yearFilter,
                                    options: YearFilter.values,
                                    labelOf: (filter) => filter.label,
                                    onChanged: (value) =>
                                        setState(() => yearFilter = value),
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(
                                  child: FilterDropdown<DurationFilter>(
                                    label: 'Durée',
                                    value: durationFilter,
                                    options: DurationFilter.values,
                                    labelOf: (filter) => filter.label,
                                    onChanged: (value) =>
                                        setState(() => durationFilter = value),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: FilterDropdown<YearFilter>(
                                    label: 'Année',
                                    value: yearFilter,
                                    options: YearFilter.values,
                                    labelOf: (filter) => filter.label,
                                    onChanged: (value) =>
                                        setState(() => yearFilter = value),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        FilterDropdown<SortOption>(
                          label: 'Trier par',
                          value: sortOption,
                          options: SortOption.values,
                          labelOf: (option) => option.label,
                          onChanged: (value) =>
                              setState(() => sortOption = value),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.movie_outlined,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${results.length} films',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const Spacer(),
                      Text(
                        'sur ${catalog.all.length}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              if (results.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off,
                    title: 'Aucun film trouvé',
                    message: 'Aucun film ne correspond à votre recherche ou à vos filtres.',
                    actionLabel: 'Réinitialiser',
                    onAction: resetFilters,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.crossAxisExtent <= 0) {
                        return const SliverToBoxAdapter(
                          child: SizedBox.shrink(),
                        );
                      }
                      return SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.62,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => MovieCard(movie: results[index]),
                          childCount: results.length,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenreChip({
    required String label,
    required bool selected,
    required IconData icon,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      avatar: Icon(
        selected ? Icons.check_rounded : icon,
        size: 17,
        color: selected ? const Color(0xFFFFD6DC) : const Color(0xFFD8B8BF),
      ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      backgroundColor: const Color(0xD9161013),
      selectedColor: const Color(0xFF5E1428),
      side: BorderSide(
        color: selected ? const Color(0xFFFF8090) : const Color(0xFF6D293A),
        width: selected ? 1.4 : 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFFE9DDE0),
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }

  IconData _genreIcon(String genre) => switch (genre) {
    MovieCatalog.action => Icons.bolt_rounded,
    MovieCatalog.adventure => Icons.explore_outlined,
    MovieCatalog.animation => Icons.animation_outlined,
    MovieCatalog.biography => Icons.person_outline_rounded,
    MovieCatalog.comedy => Icons.sentiment_very_satisfied_outlined,
    MovieCatalog.crime => Icons.policy_outlined,
    MovieCatalog.documentary => Icons.movie_creation_outlined,
    MovieCatalog.drama => Icons.theater_comedy_outlined,
    MovieCatalog.family => Icons.family_restroom_outlined,
    MovieCatalog.fantasy => Icons.auto_awesome_outlined,
    MovieCatalog.history => Icons.history_edu_outlined,
    MovieCatalog.horror => Icons.nightlight_outlined,
    MovieCatalog.musical => Icons.music_note_outlined,
    MovieCatalog.mystery => Icons.search,
    MovieCatalog.romance => Icons.favorite_border_rounded,
    MovieCatalog.scienceFiction => Icons.rocket_launch_outlined,
    MovieCatalog.thriller => Icons.local_fire_department_outlined,
    MovieCatalog.war => Icons.shield_outlined,
    _ => Icons.movie_outlined,
  };
}
