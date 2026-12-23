import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/movie_catalog.dart';
import '../data/recommendation_engine.dart';
import '../models/recommendation.dart';
import '../models/user_preferences.dart';
import '../widgets/cinematic_app_bar.dart';
import '../widgets/poster_image.dart';
import 'movie_detail_screen.dart';

class ForYouScreen extends StatelessWidget {
  final VoidCallback? onHome;
  final VoidCallback? onEditPreferences;

  const ForYouScreen({super.key, this.onHome, this.onEditPreferences});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<UserPreferences>();
    final catalog = context.read<MovieCatalog>();
    final engine = context.read<RecommendationEngine>();
    final all = engine.recommend(prefs, catalog.all);
    final matched = all.where((r) => r.hasMatch).toList();
    final others = all.where((r) => !r.hasMatch).toList();

    return Scaffold(
      appBar: CinematicAppBar(
        title: 'Pour vous',
        onBack: onHome,
        onHome: onHome,
        actions: [
          IconButton(
            tooltip: 'Comment le score est calculé',
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showRules(context),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _TasteProfileCard(
                genres: prefs.favoriteGenres,
                matchCount: matched.length,
                topScore: matched.isEmpty ? null : matched.first.score,
                onEditPreferences: onEditPreferences,
              ),
              const SizedBox(height: 20),
              if (matched.isEmpty)
                _NoRecommendations(onEditPreferences: onEditPreferences)
              else ...[
                _RecommendationSectionHeading(
                  icon: Icons.auto_awesome,
                  title: 'Vos meilleures correspondances',
                  count: matched.length,
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < matched.length; i++)
                  _RecommendationCard(rank: i + 1, recommendation: matched[i]),
              ],
              if (others.isNotEmpty) ...[
                const SizedBox(height: 20),
                _RecommendationSectionHeading(
                  icon: Icons.explore_outlined,
                  title: 'À découvrir aussi',
                  count: others.length,
                ),
                const SizedBox(height: 10),
                for (final recommendation in others)
                  _RecommendationCard(recommendation: recommendation),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showRules(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Comment sont établies les suggestions ?'),
        content: const Text(
          'Chaque film reçoit un indice selon les éléments de votre profil :\n\n'
          '• 10 points par genre en commun avec vos genres préférés.\n'
          '• Un bonus selon les genres partagés avec les films que vous avez '
          'notés 4 ou 5 (maximum 6 points).\n'
          '• 0,5 point par genre partagé avec vos favoris (maximum 3 points).\n\n'
          'Les films les mieux classés apparaissent en premier. Vous pouvez '
          'modifier vos genres, notes et favoris à tout moment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

class _TasteProfileCard extends StatelessWidget {
  final Set<String> genres;
  final int matchCount;
  final double? topScore;
  final VoidCallback? onEditPreferences;

  const _TasteProfileCard({
    required this.genres,
    required this.matchCount,
    required this.topScore,
    required this.onEditPreferences,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B0A19), Color(0xE6100B0D), Color(0xE6100B0D)],
        ),
        border: Border.all(color: const Color(0xAAFF6B7F)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3DB3132F),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_movies_outlined,
                  color: Color(0xFFFF6B7F),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Votre profil cinéma',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (onEditPreferences != null)
                  IconButton(
                    tooltip: 'Modifier mes préférences',
                    onPressed: onEditPreferences,
                    icon: const Icon(Icons.tune),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Des films choisis selon vos genres, vos notes et vos favoris.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final genre in genres)
                  Chip(
                    avatar: const Icon(
                      Icons.movie_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: Text(
                      genre,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
              ],
            ),
            const Divider(height: 28, color: Color(0x66FF6B7F)),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 80) {
                  return const SizedBox.shrink();
                }

                final metrics = [
                  _ProfileMetric(
                    icon: Icons.filter_9_plus_outlined,
                    label: 'Correspondance',
                    value: '$matchCount',
                  ),
                  _ProfileMetric(
                    icon: Icons.star_outline_rounded,
                    label: 'Meilleur score',
                    value: topScore == null
                        ? '—'
                        : '${topScore!.toStringAsFixed(1)} pts',
                  ),
                ];

                if (constraints.maxWidth < 360) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      metrics[0],
                      const SizedBox(height: 12),
                      metrics[1],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: metrics[0]),
                    const SizedBox(width: 16),
                    Expanded(child: metrics[1]),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFFFF6B7F)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              Text(value, style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecommendationSectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;

  const _RecommendationSectionHeading({
    required this.icon,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
        Text('$count', style: theme.textTheme.labelLarge),
      ],
    );
  }
}

class _NoRecommendations extends StatelessWidget {
  final VoidCallback? onEditPreferences;

  const _NoRecommendations({required this.onEditPreferences});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aucune correspondance pour le moment.',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Essayez d’ajuster vos genres pour découvrir une nouvelle sélection.',
            ),
            if (onEditPreferences != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onEditPreferences,
                  icon: const Icon(Icons.tune),
                  label: const Text('Ajuster mes goûts'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final int? rank;
  final Recommendation recommendation;

  const _RecommendationCard({this.rank, required this.recommendation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final movie = recommendation.movie;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xE6190910), Color(0xE6100B0D)],
        ),
        border: Border.all(
          color: rank == 1 ? const Color(0xAAFF6B7F) : const Color(0x8878152F),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF78152F)
                .withValues(alpha: rank == 1 ? 0.22 : 0.1),
            blurRadius: rank == 1 ? 18 : 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MovieDetailScreen(movie: movie),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: PosterImage(
                        asset: movie.posterAsset,
                        width: 76,
                        height: 112,
                      ),
                    ),
                    if (rank != null)
                      Positioned(
                        top: -5,
                        left: -5,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: const Color(0xFF8F1530),
                          foregroundColor: Colors.white,
                          child: Text(
                            '$rank',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: const Color(0xFFF4EAEC),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${movie.genresLabel}  ·  ${movie.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (recommendation.hasMatch) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              size: 15,
                              color: Color(0xFFFF8090),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${recommendation.score.toStringAsFixed(1)} pts',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: const Color(0xFFFFA0AB),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        recommendation.explanation,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFE9DDE0),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFFF8090),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
