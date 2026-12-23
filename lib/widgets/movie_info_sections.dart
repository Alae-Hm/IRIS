import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';

const _guideSurface = Color(0xFF100609);
const _guideAccent = Color(0xFFB3132F);
const _guideGold = Color(0xFFE8B64C);
const _guideMuted = Color(0xFFBFAEB1);

class MovieParentalGuide extends StatelessWidget {
  final ParentalGuide? guide;

  const MovieParentalGuide({super.key, required this.guide});

  Color _severityColor(String severity) {
    switch (severity.trim().toLowerCase()) {
      case 'severe':
      case 'sévère':
        return _guideAccent;
      case 'moderate':
      case 'modéré':
      case 'modérée':
        return _guideGold;
      case 'mild':
      case 'léger':
      case 'légère':
        return const Color(0xFF42A5F5);
      case 'none':
      case 'aucun':
      case 'aucune':
        return const Color(0xFF4CAF50);
      default:
        return _guideMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (guide == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _guideSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _guideAccent.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _guideAccent.withValues(alpha: .45),
                  ),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: _guideGold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'CLASSIFICATION',
                  style: TextStyle(
                    color: _guideMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _guideAccent.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: _guideAccent.withValues(alpha: .72),
                  ),
                ),
                child: Text(
                  guide!.rating,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (guide!.summary.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: _guideAccent, width: 2)),
              ),
              child: Text(
                guide!.summary,
                style: const TextStyle(
                  color: Colors.white,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
            ),
          ],
          if (guide!.categories.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (var index = 0; index < guide!.categories.length; index++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: index == guide!.categories.length - 1 ? 0 : 8,
                ),
                child: _ParentalCategoryTile(
                  category: guide!.categories[index],
                  severityColor: _severityColor(
                    guide!.categories[index].severity,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ParentalCategoryTile extends StatelessWidget {
  final ParentalGuideCategory category;
  final Color severityColor;

  const _ParentalCategoryTile({
    required this.category,
    required this.severityColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Material(
        color: Colors.white.withValues(alpha: .035),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
            splashColor: Colors.white.withValues(alpha: .04),
            highlightColor: Colors.transparent,
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 11),
            childrenPadding: const EdgeInsets.fromLTRB(13, 0, 13, 12),
            collapsedIconColor: _guideMuted,
            iconColor: _guideGold,
            title: Row(
              children: [
                Container(
                  key: ValueKey('parental-category-severity-${category.name}'),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: severityColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: severityColor.withValues(alpha: .35),
                        blurRadius: 7,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    category.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: severityColor.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    category.severity,
                    style: TextStyle(
                      color: severityColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            children: [
              for (final detail in category.details)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(Icons.circle, size: 5, color: _guideGold),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          detail,
                          style: const TextStyle(
                            color: _guideMuted,
                            height: 1.4,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (category.details.isEmpty)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Aucun détail supplémentaire.',
                    style: TextStyle(color: _guideMuted, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class MovieAwards extends StatelessWidget {
  final List<String> awards;

  const MovieAwards({super.key, required this.awards});

  @override
  Widget build(BuildContext context) {
    if (awards.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _guideSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final award in awards)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    color: _guideGold,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      award,
                      style: const TextStyle(color: Colors.white, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
