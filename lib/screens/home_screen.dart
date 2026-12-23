import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/movie_catalog.dart';
import '../models/movie.dart';
import '../models/user_preferences.dart';
import '../theme/app_typography.dart';
import '../widgets/favorite_button.dart';
import '../widgets/poster_image.dart';
import 'catalog_screen.dart';
import 'movie_detail_screen.dart';
import 'watchlist_screen.dart';
import '../theme/screens/home_screen_theme.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onOpenTab;
  final VoidCallback? onOpenFavorites;

  const HomeScreen({super.key, required this.onOpenTab, this.onOpenFavorites});

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<MovieCatalog>();
    final selectedGenres = context.watch<UserPreferences>().favoriteGenres;
    final movies = catalog.all;

    final recent = movies.where((m) => m.year >= 2020).toList()
      ..sort((a, b) => b.year.compareTo(a.year));
    final shortFilms = movies.where((m) => m.durationMinutes < 100).toList()
      ..sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
    final classics = movies.where((m) => m.year < 2000).toList()
      ..sort((a, b) => a.year.compareTo(b.year));
    final topRated = movies.where((m) => m.imdbRating != null).toList()
      ..sort((a, b) => b.imdbRating!.compareTo(a.imdbRating!));
    final narrowAppBar = MediaQuery.sizeOf(context).width < 240;
    final featuredCandidates = selectedGenres.isEmpty
        ? List<Movie>.of(topRated)
        : movies
              .where((movie) => movie.genres.any(selectedGenres.contains))
              .toList();
    featuredCandidates.sort((a, b) {
      final aGenreMatches = a.genres.where(selectedGenres.contains).length;
      final bGenreMatches = b.genres.where(selectedGenres.contains).length;
      final byGenreMatch = bGenreMatches.compareTo(aGenreMatches);
      if (byGenreMatch != 0) return byGenreMatch;

      final byRating = (b.imdbRating ?? 0).compareTo(a.imdbRating ?? 0);
      if (byRating != 0) return byRating;
      return b.year.compareTo(a.year);
    });
    final featured = featuredCandidates.take(5).toList();
    final popular = catalog.genrePopularity().take(8).toList();
    final kidsMovies =
        movies
            .where(
              (movie) =>
                  movie.genres.contains(MovieCatalog.animation) ||
                  movie.genres.contains(MovieCatalog.family),
            )
            .toList()
          ..sort((a, b) => (b.imdbRating ?? 0).compareTo(a.imdbRating ?? 0));

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          'IRIS',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.8),
        ),
        actions: narrowAppBar
            ? [
                PopupMenuButton<String>(
                  tooltip: 'Autres actions',
                  onSelected: (action) {
                    if (action == 'search') onOpenTab(1);
                    if (action == 'preferences') onOpenTab(4);
                    if (action == 'watchlist') _openWatchlist(context);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'search', child: Text('Rechercher')),
                    PopupMenuItem(
                      value: 'preferences',
                      child: Text('Préférences'),
                    ),
                    PopupMenuItem(
                      value: 'watchlist',
                      child: Text('Liste à regarder'),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: 'Ouvrir les favoris',
                  onPressed: onOpenFavorites ?? () => onOpenTab(3),
                  icon: const Icon(Icons.favorite_outline),
                ),
              ]
            : [
                IconButton(
                  tooltip: 'Rechercher un film',
                  onPressed: () => onOpenTab(1),
                  icon: const Icon(Icons.search),
                ),
                IconButton(
                  tooltip: 'Ouvrir les préférences',
                  onPressed: () => onOpenTab(4),
                  icon: const Icon(Icons.tune),
                ),
                IconButton(
                  tooltip: 'Ouvrir la liste à regarder plus tard',
                  onPressed: () => _openWatchlist(context),
                  icon: const Icon(Icons.bookmark_outline),
                ),
                IconButton(
                  tooltip: 'Ouvrir les favoris',
                  onPressed: onOpenFavorites ?? () => onOpenTab(3),
                  icon: const Icon(Icons.favorite_outline),
                ),
              ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth >= 900 ? 28.0 : 16.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1600),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  16,
                  horizontalPadding,
                  32,
                ),
                children: [
                  if (featured.isEmpty)
                    _NoFeaturedMovies(onEditPreferences: () => onOpenTab(4))
                  else
                    _FeaturedMovieHero(
                      movies: featured,
                      onOpen: (movie) => _openMovie(context, movie),
                    ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                    icon: Icons.category_outlined,
                    title: 'Explorer par genre',
                    actionLabel: 'Tout voir',
                    onAction: () {
                      _openPopularGenres(context, popular);
                    },
                  ),
                  _PopularGenreRail(
                    genres: popular,
                    onSelect: (genre) => _openGenre(context, genre),
                  ),
                  const SizedBox(height: 28),
                  _SectionTitle(
                    icon: Icons.fiber_new_rounded,
                    title: 'Films récents',
                    actionLabel: 'Tout voir',
                    onAction: () => onOpenTab(1),
                  ),
                  _MovieCarousel(
                    movies: recent.take(10).toList(),
                    onHome: () => onOpenTab(0),
                  ),
                  const SizedBox(height: 28),
                  _SectionTitle(
                    icon: Icons.emoji_events_outlined,
                    title: 'Top 10',
                    actionLabel: 'Tout voir',
                    onAction: () => onOpenTab(1),
                  ),
                  _MovieCarousel(
                    movies: topRated.take(10).toList(),
                    onHome: () => onOpenTab(0),
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle(
                    icon: Icons.family_restroom_outlined,
                    title: 'Pour les enfants',
                  ),
                  _MovieCarousel(
                    movies: kidsMovies.take(10).toList(),
                    onHome: () => onOpenTab(0),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle(
                    icon: Icons.timer_outlined,
                    title: 'Films courts · moins de 100 min',
                  ),
                  _MovieCarousel(
                    movies: shortFilms,
                    onHome: () => onOpenTab(0),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle(
                    icon: Icons.local_movies_outlined,
                    title: 'Classiques · avant 2000',
                  ),
                  _MovieCarousel(movies: classics, onHome: () => onOpenTab(0)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openMovie(BuildContext context, Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MovieDetailScreen(movie: movie),
      ),
    );
  }

  void _openWatchlist(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => WatchlistScreen(
          titleOf: (movie) => (movie as Movie).title,
          posterUrlOf: (movie) => (movie as Movie).posterAsset,
          yearOf: (movie) => (movie as Movie).year.toString(),
          genresOf: (movie) => (movie as Movie).genres.join(' • '),
          
        ),
      ),
    );
  }

  Future<void> _openPopularGenres(
    BuildContext context,
    List<MapEntry<String, int>> popular,
  ) async {
    final selectedGenre = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Explorer les genres',
              textAlign: TextAlign.center,
              style: Theme.of(sheetContext).textTheme.titleLarge
                  ?.copyWith(color: const Color(0xFF6A040F)),
            ),
            const SizedBox(height: 4),
            Text(
              'Choisissez un genre pour filtrer le catalogue.',
              textAlign: TextAlign.center,
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.55,
              ),
              child: SingleChildScrollView(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in popular)
                      ActionChip(
                        label: Text(
                          '${entry.key} · ${entry.value}',
                          style: Theme.of(sheetContext).textTheme.labelLarge
                              ?.copyWith(color: HomeScreenTheme.heroTextColor),
                        ),
                        onPressed: () =>
                            Navigator.of(sheetContext).pop(entry.key),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || selectedGenre == null) return;
    await _openGenre(context, selectedGenre);
  }

  Future<void> _openGenre(BuildContext context, String selectedGenre) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CatalogScreen(initialGenre: selectedGenre),
      ),
    );
  }
}

class _PopularGenreRail extends StatelessWidget {
  final List<MapEntry<String, int>> genres;
  final ValueChanged<String> onSelect;

  const _PopularGenreRail({required this.genres, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: genres.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = genres[index].key;
          return ActionChip(
            avatar: const Icon(
              Icons.local_movies_outlined,
              size: 17,
              color: Colors.white,
            ),
            label: Text(genre, style: const TextStyle(color: Colors.white)),
            onPressed: () => onSelect(genre),
          );
        },
      ),
    );
  }
}

class _NoFeaturedMovies extends StatelessWidget {
  final VoidCallback onEditPreferences;

  const _NoFeaturedMovies({required this.onEditPreferences});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aucun film ne correspond à tes genres préférés.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton(
              onPressed: onEditPreferences,
              child: const Text('Modifier mes préférences'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedMovieHero extends StatefulWidget {
  final List<Movie> movies;
  final ValueChanged<Movie> onOpen;

  const _FeaturedMovieHero({required this.movies, required this.onOpen});

  @override
  State<_FeaturedMovieHero> createState() => _FeaturedMovieHeroState();
}

class _FeaturedMovieHeroState extends State<_FeaturedMovieHero> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _FeaturedMovieHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_hasSameMovieOrder(oldWidget.movies, widget.movies)) return;

    _currentPage = 0;
    if (_pageController.hasClients) _pageController.jumpToPage(0);
  }

  bool _hasSameMovieOrder(List<Movie> first, List<Movie> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index].id != second[index].id) return false;
    }
    return true;
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final indicators = [
          for (var index = 0; index < widget.movies.length; index++)
            SizedBox(
              width: 36,
              height: 32,
              child: InkWell(
                key: ValueKey('featured-indicator-$index'),
                onTap: () => _goToPage(index),
                borderRadius: BorderRadius.circular(8),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: _currentPage == index ? 24 : 8,
                    height: 6,
                    decoration: HomeScreenTheme.indicator(
                      _currentPage == index,
                    ),
                  ),
                ),
              ),
            ),
        ];
        final pageCount = Text(
          compact
              ? '${_currentPage + 1}/${widget.movies.length}'
              : '${_currentPage + 1} / ${widget.movies.length}  À LA UNE',
          style: theme.textTheme.labelSmall?.copyWith(
            color: HomeScreenTheme.heroSecondaryTextColor,
            letterSpacing: 1,
          ),
        );
        final pageNavigation = constraints.maxWidth < 220
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  pageCount,
                  Wrap(alignment: WrapAlignment.center, children: indicators),
                ],
              )
            : Row(children: [...indicators, const Spacer(), pageCount]);

        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: compact ? 410 : 460,
                child: PageView.builder(
                  key: const ValueKey('featured-carousel'),
                  controller: _pageController,
                  itemCount: widget.movies.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final movie = widget.movies[index];
                    return Stack(
                      key: ValueKey('featured-movie-${movie.id}'),
                      fit: StackFit.expand,
                      children: [
                        PosterImage(asset: movie.posterAsset),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: HomeScreenTheme.heroOverlay,
                          ),
                        ),
                        Positioned(
                          top: 14,
                          left: 16,
                          child: _HeroPill(
                            icon: Icons.local_movies_outlined,
                            label:
                                'À LA UNE  ${index + 1}/${widget.movies.length}',
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: DecoratedBox(
                            decoration: HomeScreenTheme.heroFavoriteBackground,
                            child: FavoriteButton(
                              movieId: movie.id,
                              unselectedColor:
                                  HomeScreenTheme.favoriteUnselectedColor,
                              selectedColor: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 22,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                movie.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontFamily:
                                      AppTypography.movieTitle.fontFamily,
                                  fontWeight:
                                      AppTypography.movieTitle.fontWeight,
                                  color: HomeScreenTheme.heroTextColor,
                                  fontSize: compact ? 30 : 40,
                                  shadows: const [
                                    Shadow(
                                      color: HomeScreenTheme.heroShadowColor,
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _HeroPill(
                                    icon: Icons.calendar_today_outlined,
                                    label: '${movie.year}',
                                  ),
                                  if (movie.imdbRating != null)
                                    _HeroPill(
                                      icon: Icons.star_rounded,
                                      label:
                                          'IMDb ${movie.imdbRating!.toStringAsFixed(1)}',
                                      iconColor: HomeScreenTheme.heroRating,
                                    ),
                                  if ((movie.parentalGuide?.rating ?? '')
                                      .isNotEmpty)
                                    _HeroPill(
                                      icon: Icons.verified_user_outlined,
                                      label: movie.parentalGuide!.rating,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.category_outlined,
                                    size: 14,
                                    color:
                                        HomeScreenTheme.heroSecondaryTextColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      'Genre · ${movie.genresLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: HomeScreenTheme
                                                .heroSecondaryTextColor,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              IconButton(
                                key: const ValueKey('featured-details-button'),
                                tooltip: 'Découvrir ce film',
                                onPressed: () => widget.onOpen(movie),
                                icon: const Icon(Icons.arrow_forward_rounded),
                                color: HomeScreenTheme.detailButtonColor,
                                constraints: const BoxConstraints.tightFor(
                                  width: 40,
                                  height: 40,
                                ),
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            pageNavigation,
          ],
        );
      },
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;

  const _HeroPill({
    required this.icon,
    required this.label,
    this.iconColor = HomeScreenTheme.heroTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: HomeScreenTheme.pillDecoration,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: HomeScreenTheme.heroTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionTitle({
    required this.icon,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final theme = Theme.of(context);
          final leading = Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF350A18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF8F1530)),
            ),
            child: Icon(icon, color: const Color(0xFFFF8090), size: 20),
          );
          final heading = Text(
            title,
            maxLines: constraints.maxWidth < 280 ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: HomeScreenTheme.detailText,
            ),
          );

          if (constraints.maxWidth < 280) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    leading,
                    const SizedBox(width: 11),
                    Expanded(child: heading),
                  ],
                ),
                if (actionLabel != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onAction,
                      child: Text(actionLabel!),
                    ),
                  ),
              ],
            );
          }

          return Row(
            children: [
              leading,
              const SizedBox(width: 11),
              Expanded(child: heading),
              if (actionLabel != null)
                TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          );
        },
      ),
    );
  }
}

/// Liste horizontale de petites affiches.
class _MovieCarousel extends StatelessWidget {
  final List<Movie> movies;
  final VoidCallback? onHome;

  const _MovieCarousel({required this.movies, this.onHome});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 274,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return Padding(
            padding: const EdgeInsets.fromLTRB(5, 5, 9, 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MovieDetailScreen(movie: movie),
                  ),
                );
              },
              child: SizedBox(
                width: 142,
                child: Container(
                  decoration: HomeScreenTheme.movieCardFrame(index == 0),
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: SizedBox(
                          width: 130,
                          height: 174,
                          child: PosterImage(asset: movie.posterAsset),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: HomeScreenTheme.detailText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Color(0xFFFF8090),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${movie.year}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: HomeScreenTheme.detailText),
                          ),
                          const Spacer(),
                          if (movie.imdbRating != null) ...[
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: HomeScreenTheme.heroRating,
                            ),
                            Text(
                              movie.imdbRating!.toStringAsFixed(1),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: HomeScreenTheme.detailText),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}