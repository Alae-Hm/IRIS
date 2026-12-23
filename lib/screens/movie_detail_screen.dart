import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/movie_catalog.dart';
import '../data/recommendation_engine.dart';
import '../models/movie.dart';
import '../models/recommendation.dart';
import '../models/user_preferences.dart';
import '../theme/app_typography.dart';
import '../widgets/favorite_button.dart';
import '../widgets/movie_gallery.dart';
import '../widgets/movie_info_sections.dart';
import '../widgets/movie_trailer.dart';
import '../widgets/poster_image.dart';
import '../widgets/rating_stars.dart';
import '../widgets/watchlist_button.dart';
import '../theme/screens/movie_detail_screen_theme.dart';

const _noir = MovieDetailScreenTheme.noir;
const _cherry = MovieDetailScreenTheme.cherry;
const _wine = MovieDetailScreenTheme.wine;
const _rouge = MovieDetailScreenTheme.rouge;
const _blanc = MovieDetailScreenTheme.blanc;
const _or = MovieDetailScreenTheme.or;
const _heading = MovieDetailScreenTheme.sectionHeading;

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final _detailsKey = GlobalKey();
  final _trailerKey = GlobalKey<MovieTrailerState>();
  Timer? _timer;

  Movie get movie => widget.movie;

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return hours > 0
        ? '$hours h ${remainingMinutes.toString().padLeft(2, '0')}'
        : '$remainingMinutes min';
  }

  @override
  void initState() {
    super.initState();
    _checkAfterFrame();
  }

  @override
  void didUpdateWidget(covariant MovieDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.movie.trailerAsset != movie.trailerAsset) _checkAfterFrame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _checkAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateTrailerVisibility();
    });
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is ScrollStartNotification || n is ScrollUpdateNotification) {
      _scheduleTrailerVisibilityCheck();
    } else if (n is ScrollEndNotification) {
      _timer?.cancel();
      _timer = null;
      _checkAfterFrame();
    }
    return false;
  }

  void _scheduleTrailerVisibilityCheck() {
    if (_timer?.isActive ?? false) return;
    _timer = Timer(const Duration(milliseconds: 180), () {
      _timer = null;
      if (mounted) _updateTrailerVisibility();
    });
  }

  void _updateTrailerVisibility() {
    final box = _trailerKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      _trailerKey.currentState?.setViewportVisible(false);
      return;
    }
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    final screen = MediaQuery.sizeOf(context).height;
    final visible = (bottom < screen ? bottom : screen) - (top > 0 ? top : 0);
    _trailerKey.currentState?.setViewportVisible(
      visible >= box.size.height * 0.5,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _rouge,
        brightness: Brightness.dark,
      ).copyWith(primary: MovieDetailScreenTheme.lightAccent, surface: _cherry),
      fontFamily: AppTypography.bodyFamily,
      textTheme: Theme.of(context).textTheme,
      scaffoldBackgroundColor: _noir,
    );

    return Theme(
      data: theme,
      child: Scaffold(
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                centerTitle: true,
                backgroundColor: _noir.withValues(alpha: 0.9),
                surfaceTintColor: MovieDetailScreenTheme.surfaceTint,
                leading: IconButton(
                  tooltip: 'Retour',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  color: _blanc,
                ),
                title: Text(
                  'Détails du film',
                  style: _heading.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(2),
                  child: SizedBox(
                    height: 2,
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: MovieDetailScreenTheme.detailDivider,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _hero(context)),
              const SliverToBoxAdapter(child: _FilmStrip()),
              SliverToBoxAdapter(child: _body()),
            ],
          ),
        ),
      ),
    );
  }

  // Bouton "Déjà vu / À voir"
  Widget _watchedButton() {
    return Consumer<UserPreferences>(
      builder: (context, prefs, _) {
        final seen = prefs.isWatched(movie.id);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: OutlinedButton.icon(
            onPressed: () => prefs.toggleWatched(movie.id),
            style: OutlinedButton.styleFrom(
              backgroundColor: seen ? _rouge : _cherry.withValues(alpha: 0.6),
              foregroundColor: _blanc,
              side: BorderSide(
                color: seen ? _rouge : _rouge.withValues(alpha: 0.6),
                width: 1.5,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(
              seen ? Icons.visibility_rounded : Icons.visibility_outlined,
              size: 18,
              color: _blanc,
            ),
            label: Text(
              seen ? 'Vu' : 'À voir',
              style: MovieDetailScreenTheme.watchedButtonLabel,
            ),
          ),
        );
      },
    );
  }

  Widget _hero(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final small = width < 600;
    final rawCode = movie.parentalGuide?.rating.trim() ?? '';
    final showCode =
        rawCode.isNotEmpty &&
        rawCode.toLowerCase() != 'non classé' &&
        rawCode.toLowerCase() != 'unrated';

    final backdrop = movie.galleryAssets.isNotEmpty
        ? movie.galleryAssets.first
        : movie.posterAsset;

    final poster = _FloatingPoster(
      child: Container(
        width: width < 480 ? 170 : (width * 0.24).clamp(130.0, 230.0),
        padding: const EdgeInsets.all(4),
        decoration: MovieDetailScreenTheme.posterCard,
        child: AspectRatio(
          aspectRatio: 2 / 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: PosterImage(asset: movie.posterAsset),
          ),
        ),
      ),
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              movie.title,
              style: MovieDetailScreenTheme.movieTitle.copyWith(
                fontSize: (width * 0.05).clamp(28.0, 52.0),
                height: 1.05,
              ),
            ),
            if (showCode)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: MovieDetailScreenTheme.parentalBadge,
                child: Text(
                  rawCode,
                  style: MovieDetailScreenTheme.parentalRating,
                ),
              ),
          ],
        ),
        if (movie.tagline?.trim().isNotEmpty ?? false) ...[
          const SizedBox(height: 8),
          // Police différente pour la Tagline (Style tech / élégant)
          Text(movie.tagline!, style: MovieDetailScreenTheme.tagline(small)),
        ],
        const SizedBox(height: 16),
        // Métadonnées épurées
        Wrap(
          spacing: 20,
          runSpacing: 10,
          children: [
            if (movie.imdbRating != null)
              _fact(
                Icons.star_rounded,
                '${movie.imdbRating!.toStringAsFixed(1)} IMDb',
                _or,
              ),
            if (movie.year > 0)
              _fact(Icons.calendar_today_rounded, '${movie.year}'),
            if (movie.durationMinutes > 0)
              _fact(
                Icons.schedule_rounded,
                _formatDuration(movie.durationMinutes),
              ),
            if (movie.language?.trim().isNotEmpty ?? false)
              _fact(Icons.language_rounded, movie.language!),
          ],
        ),
        const SizedBox(height: 18),
        // Actions héro : vu, favoris et liste à regarder.
        Wrap(
          spacing: 14,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _watchedButton(),
            FavoriteButton(
              movieId: movie.id,
              showSnackBar: true,
              unselectedColor: _blanc,
              selectedColor: _rouge,
            ),
            WatchlistIconButton(movie: movie, color: _blanc),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final genre in movie.genres)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: MovieDetailScreenTheme.genreBadge,
                child: Text(genre, style: MovieDetailScreenTheme.genreLabel),
              ),
          ],
        ),
      ],
    );

    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Image.asset(
                backdrop,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(color: _cherry),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(decoration: MovieDetailScreenTheme.heroScrim),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  small ? 18 : 40,
                  small ? 30 : 60,
                  small ? 18 : 40,
                  36,
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - t)),
                      child: child,
                    ),
                  ),
                  child: width < 480
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(child: poster),
                            const SizedBox(height: 22),
                            info,
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            poster,
                            SizedBox(width: small ? 16 : 36),
                            Expanded(child: info),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fact(IconData icon, String value, [Color color = _rouge]) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 6),
      Flexible(child: Text(value, style: MovieDetailScreenTheme.fact)),
    ],
  );

  Widget _card(
    IconData icon,
    String title,
    Widget child,
  ) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeOut,
    builder: (context, value, animChild) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 20 * (1 - value)),
        child: animChild,
      ),
    ),
    child: Material(
      color: _cherry,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: _wine.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: MovieDetailScreenTheme.sectionHeader,
            child: Row(
              children: [
                Icon(icon, size: 18, color: _blanc),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: _heading.copyWith(fontSize: 16)),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    ),
  );

  Widget _stack(List<Widget> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in items)
        Padding(padding: const EdgeInsets.only(bottom: 20), child: item),
    ],
  );

  Widget _split(List<Widget> left, List<Widget> right) => LayoutBuilder(
    builder: (context, c) {
      if (c.maxWidth < 850 || left.isEmpty || right.isEmpty) {
        return _stack([...left, ...right]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 7, child: _stack(left)),
          const SizedBox(width: 20),
          Expanded(flex: 5, child: _stack(right)),
        ],
      );
    },
  );

  Widget _body() {
    final credits = <(String, String?)>[
      ('Réalisateur', movie.director),
      ('Scénariste', movie.screenwriter),
      ('Producteur', movie.producer),
      ('Directeur photo', movie.cinematographer),
      ('Société de production', movie.productionCompany),
      ('Origine', movie.originCountry),
    ].where((e) => e.$2?.trim().isNotEmpty ?? false).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          key: _detailsKey,
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _split(
                [
                  if (movie.trailerAsset != null)
                    _card(
                      Icons.play_circle_outline_rounded,
                      'Bande-annonce',
                      MovieTrailer(
                        key: _trailerKey,
                        assetPath: movie.trailerAsset!,
                        identity: movie.id,
                        title: movie.title,
                      ),
                    ),
                ],
                [
                  if (movie.synopsis.trim().isNotEmpty)
                    _card(
                      Icons.auto_stories_outlined,
                      'Synopsis',
                      Text(
                        movie.synopsis,
                        style: MovieDetailScreenTheme.synopsis,
                      ),
                    ),
                  if (credits.isNotEmpty)
                    _card(
                      Icons.movie_creation_outlined,
                      'Équipe du film',
                      _credits(credits),
                    ),
                ],
              ),
              if (movie.cast.isNotEmpty)
                _stack([_card(Icons.groups_outlined, 'Casting', _cast())]),
              _split(
                [
                  if (movie.galleryAssets.isNotEmpty)
                    _card(
                      Icons.photo_library_outlined,
                      'Galerie',
                      MovieGallery(assets: movie.galleryAssets),
                    ),
                ],
                [
                  _card(
                    Icons.star_rounded,
                    'Votre note & Statut',
                    Column(children: [_rating()]),
                  ),
                  if (movie.awards.isNotEmpty)
                    _card(
                      Icons.emoji_events_outlined,
                      'Distinctions',
                      MovieAwards(awards: movie.awards),
                    ),
                ],
              ),
              // Espacement augmenté avant le Parental Guide
              const SizedBox(height: 10),
              if (movie.parentalGuide != null)
                _card(
                  Icons.shield_outlined,
                  'Guide parental',
                  MovieParentalGuide(guide: movie.parentalGuide),
                ),
              // Espacement élégant et aéré avant la section recommandations
              const SizedBox(height: 20),
              _recommendations(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recommendations() => Consumer<UserPreferences>(
    builder: (context, prefs, _) {
      if (prefs.favoriteGenres.isEmpty) return const SizedBox.shrink();

      final suggestions = context
          .read<RecommendationEngine>()
          .recommend(prefs, context.read<MovieCatalog>().all)
          .where(
            (recommendation) =>
                recommendation.movie.id != movie.id &&
                recommendation.commonGenres.isNotEmpty,
          )
          .take(6)
          .toList();

      return _card(
        Icons.auto_awesome_rounded,
        'À découvrir ensuite',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choisi selon vos genres : '
              '${prefs.favoriteGenres.join(' · ')}',
              style: MovieDetailScreenTheme.recommendationExplanation,
            ),
            const SizedBox(height: 14),
            if (suggestions.isEmpty)
              const Text(
                'Aucun autre film du catalogue ne correspond encore à vos goûts.',
                style: MovieDetailScreenTheme.emptyRecommendationExplanation,
              )
            else
              SizedBox(
                height: 244,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: suggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) =>
                      _recommendationTile(suggestions[index]),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _recommendationTile(Recommendation recommendation) {
    final suggestedMovie = recommendation.movie;
    return SizedBox(
      key: ValueKey('detail-recommendation-${suggestedMovie.id}'),
      width: 142,
      child: Material(
        color: MovieDetailScreenTheme.recommendationCard,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: _rouge.withValues(alpha: 0.4)),
        ),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => MovieDetailScreen(movie: suggestedMovie),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PosterImage(asset: suggestedMovie.posterAsset),
                    Positioned(
                      left: 7,
                      right: 7,
                      bottom: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: MovieDetailScreenTheme.commonGenreBadge,
                        child: Text(
                          recommendation.commonGenres.take(2).join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: MovieDetailScreenTheme.recommendationGenres,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestedMovie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: MovieDetailScreenTheme.recommendationTitle,
                    ),
                    if (suggestedMovie.year > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${suggestedMovie.year}',
                        style: MovieDetailScreenTheme.recommendationYear,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cast() => LayoutBuilder(
    builder: (context, c) {
      final count = c.maxWidth >= 900
          ? 4
          : c.maxWidth >= 620
          ? 3
          : c.maxWidth >= 380
          ? 2
          : 1;
      final width = (c.maxWidth - 10 * (count - 1)) / count;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final member in movie.cast)
            Container(
              width: width,
              padding: const EdgeInsets.all(10),
              decoration: MovieDetailScreenTheme.castCard,
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _wine,
                    foregroundColor: _blanc,
                    child: Text(
                      member.actor.isEmpty
                          ? '?'
                          : member.actor[0].toUpperCase(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.actor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: MovieDetailScreenTheme.castActor,
                        ),
                        if (member.role.trim().isNotEmpty)
                          Text(
                            member.role,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MovieDetailScreenTheme.castRole,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _credits(List<(String, String?)> entries) => LayoutBuilder(
    builder: (context, c) {
      final count = c.maxWidth >= 380 ? 3 : 2;
      final width = (c.maxWidth - 14 * (count - 1)) / count;
      return Wrap(
        spacing: 14,
        runSpacing: 18,
        children: [
          for (final e in entries)
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.$1, style: MovieDetailScreenTheme.creditLabel),
                  const SizedBox(height: 3),
                  Text(e.$2!, style: _heading.copyWith(fontSize: 15)),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _rating() => Consumer<UserPreferences>(
    builder: (context, prefs, _) {
      final rating = prefs.ratingOf(movie.id);
      final theme = Theme.of(context);
      return Column(
        children: [
          Theme(
            data: theme.copyWith(
              colorScheme: theme.colorScheme.copyWith(primary: _or),
              iconTheme: const IconThemeData(color: _or),
            ),
            child: RatingStars(
              rating: rating,
              onChanged: (value) => prefs.rate(movie.id, value),
            ),
          ),
          Text(
            rating == null ? 'Pas encore noté' : 'Votre note : $rating/5',
            style: MovieDetailScreenTheme.ratingLabel,
          ),
          if (rating != null)
            TextButton(
              onPressed: () => prefs.clearRating(movie.id),
              child: const Text('Retirer ma note'),
            ),
        ],
      );
    },
  );
}

class _FloatingPoster extends StatefulWidget {
  final Widget child;

  const _FloatingPoster({required this.child});

  @override
  State<_FloatingPoster> createState() => _FloatingPosterState();
}

class _FloatingPosterState extends State<_FloatingPoster> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedSlide(
        offset: _hovered ? const Offset(0, -0.025) : Offset.zero,
        duration: duration,
        curve: Curves.easeOutCubic,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 850),
          curve: Curves.easeOutBack,
          builder: (context, progress, child) => Transform.translate(
            offset: Offset(0, 16 * (1 - progress)),
            child: Transform.rotate(
              angle: 0.025 * (1 - progress),
              child: child,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Bande de pellicule qui sépare l'affiche des détails.
class _FilmStrip extends StatelessWidget {
  const _FilmStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      color: _wine,
      child: LayoutBuilder(
        builder: (context, c) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < c.maxWidth ~/ 26; i++)
              Container(
                width: 12,
                height: 14,
                decoration: MovieDetailScreenTheme.ratingDot,
              ),
          ],
        ),
      ),
    );
  }
}
