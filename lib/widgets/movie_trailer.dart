import 'package:material_ui/material_ui.dart';

import '../player/movie_player_view.dart';

class MovieTrailer extends StatefulWidget {
  final String assetPath;
  final String? identity;
  final String? title;

  const MovieTrailer({
    super.key,
    required this.assetPath,
    this.identity,
    this.title,
  });

  @override
  State<MovieTrailer> createState() => MovieTrailerState();
}

class MovieTrailerState extends State<MovieTrailer> {
  final _playerKey = GlobalKey<MoviePlayerViewState>();

  void setViewportVisible(bool visible) {
    _playerKey.currentState?.setViewportVisible(visible);
  }

  @override
  Widget build(BuildContext context) {
    return MoviePlayerView(
      key: _playerKey,
      assetPath: widget.assetPath,
      identity: widget.identity ?? widget.assetPath,
      title: widget.title,
    );
  }
}
