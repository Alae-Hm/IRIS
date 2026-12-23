import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../screens/movie_detail_screen.dart';
import '../theme/app_typography.dart';
import 'favorite_button.dart';
import 'poster_image.dart';

class MovieListTile extends StatelessWidget {
  final Movie movie;
  final String? subtitle;

  const MovieListTile({super.key, required this.movie, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: PosterImage(asset: movie.posterAsset, width: 44, height: 66),
      ),
      title: Text(
        movie.title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontFamily: AppTypography.movieTitle.fontFamily,
          fontWeight: AppTypography.movieTitle.fontWeight,
        ),
      ),
      subtitle: Text(subtitle ?? '${movie.genresLabel}\n${movie.year}'),
      isThreeLine: true,
      trailing: FavoriteButton(movieId: movie.id),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
        );
      },
    );
  }
}
