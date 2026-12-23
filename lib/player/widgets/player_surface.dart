import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../movie_player_controller.dart';
import '../player_theme.dart';
import 'player_controls_overlay.dart';
import 'player_gesture_layer.dart';

/// Video + gestures + controls. Used by both the inline player and the
/// fullscreen page; it only *displays* the shared [MoviePlayerController].
class PlayerSurface extends StatelessWidget {
  const PlayerSurface({
    super.key,
    required this.controller,
    required this.isFullscreen,
    required this.onToggleFullscreen,
    this.title,
  });

  final MoviePlayerController controller;
  final bool isFullscreen;
  final VoidCallback onToggleFullscreen;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: MouseRegion(
        onHover: (_) => controller.showControls(), // desktop hover
        child: ColoredBox(
          color: Colors.black,
          child: ListenableBuilder(
            listenable: controller,
            builder: (BuildContext context, Widget? _) {
              switch (controller.status) {
                case PlayerStatus.loading:
                  return const Center(
                    child: CircularProgressIndicator(
                      color: PlayerTheme.accent,
                      strokeWidth: 3,
                    ),
                  );
                case PlayerStatus.error:
                  return _ErrorView(message: controller.errorMessage);
                case PlayerStatus.ready:
                  return _buildReady();
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildReady() {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Center(
          child: AspectRatio(
            aspectRatio: controller.aspectRatio,
            child: VideoPlayer(controller.video),
          ),
        ),
        if (controller.isBuffering && controller.isPlaying)
          const IgnorePointer(
            child: Center(
              child: CircularProgressIndicator(
                color: PlayerTheme.accent,
                strokeWidth: 3,
              ),
            ),
          ),
        if (!controller.isInPip) ...<Widget>[
          PlayerGestureLayer(controller: controller),
          PlayerControlsOverlay(
            controller: controller,
            isFullscreen: isFullscreen,
            onToggleFullscreen: onToggleFullscreen,
            title: title,
          ),
        ],
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            color: PlayerTheme.accent,
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            message ?? 'Playback error.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
