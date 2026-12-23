import 'package:material_ui/material_ui.dart';

import '../movie_player_controller.dart';
import '../player_theme.dart';
import 'player_menus.dart';
import 'player_progress_bar.dart';

class _Metrics {
  const _Metrics({
    required this.icon,
    required this.skip,
    required this.play,
    required this.pad,
    required this.gap,
  });

  final double icon;
  final double skip;
  final double play;
  final double pad;
  final double gap;

  static const _Metrics compact = _Metrics(
    icon: 24,
    skip: 34,
    play: 56,
    pad: 12,
    gap: 20,
  );
  static const _Metrics roomy = _Metrics(
    icon: 28,
    skip: 42,
    play: 72,
    pad: 20,
    gap: 44,
  );

  static _Metrics of(BoxConstraints c) =>
      c.maxWidth >= 600 && c.maxHeight >= 300 ? roomy : compact;
}

/// Fading controls layer: scrims, top bar, center transport, bottom bar.
class PlayerControlsOverlay extends StatelessWidget {
  const PlayerControlsOverlay({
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
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final _Metrics m = _Metrics.of(constraints);
        return ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? _) {
            final bool visible = controller.controlsVisible;
            final Widget content = Column(
              children: <Widget>[
                _TopBar(
                  metrics: m,
                  title: title,
                  isFullscreen: isFullscreen,
                  onToggleFullscreen: onToggleFullscreen,
                ),
                Expanded(
                  child: Center(
                    child: _CenterControls(controller: controller, metrics: m),
                  ),
                ),
                _BottomBar(controller: controller, metrics: m),
              ],
            );
            return ExcludeSemantics(
              excluding: !visible,
              child: IgnorePointer(
                ignoring:
                    !visible, // hidden controls can never be tapped by accident
                child: AnimatedOpacity(
                  opacity: visible ? 1 : 0,
                  duration: PlayerTheme.fade,
                  curve: Curves.easeOut,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      const _Scrims(),
                      if (controller.errorMessage != null &&
                          controller.status == PlayerStatus.ready)
                        Positioned(
                          top: m.pad + 44,
                          left: m.pad,
                          right: m.pad,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: PlayerTheme.surface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                controller.errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      isFullscreen ? SafeArea(child: content) : content,
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Scrims extends StatelessWidget {
  const _Scrims();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ColoredBox(color: Color(0x33000000)),
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: 110,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: PlayerTheme.topScrim),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: 170,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: PlayerTheme.bottomScrim),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.metrics,
    required this.isFullscreen,
    required this.onToggleFullscreen,
    this.title,
  });

  final _Metrics metrics;
  final bool isFullscreen;
  final VoidCallback onToggleFullscreen;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        metrics.pad / 2,
        metrics.pad / 2,
        metrics.pad / 2,
        0,
      ),
      child: Row(
        children: <Widget>[
          if (isFullscreen) ...<Widget>[
            IconButton(
              tooltip: 'Back',
              iconSize: metrics.icon,
              color: Colors.white,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: onToggleFullscreen,
            ),
            Expanded(
              child: Text(
                title ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ] else
            const Spacer(),
          IconButton(
            tooltip: isFullscreen ? 'Exit fullscreen' : 'Fullscreen',
            iconSize: metrics.icon + 2,
            color: Colors.white,
            icon: Icon(
              isFullscreen
                  ? Icons.fullscreen_exit_rounded
                  : Icons.fullscreen_rounded,
            ),
            onPressed: onToggleFullscreen,
          ),
        ],
      ),
    );
  }
}

class _CenterControls extends StatelessWidget {
  const _CenterControls({required this.controller, required this.metrics});

  final MoviePlayerController controller;
  final _Metrics metrics;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          tooltip: 'Rewind 10 seconds',
          iconSize: metrics.skip,
          color: Colors.white,
          icon: const Icon(Icons.replay_10_rounded),
          onPressed: () => controller.skip(-MoviePlayerController.skipStep),
        ),
        SizedBox(width: metrics.gap),
        _PlayPauseButton(controller: controller, size: metrics.play),
        SizedBox(width: metrics.gap),
        IconButton(
          tooltip: 'Forward 10 seconds',
          iconSize: metrics.skip,
          color: Colors.white,
          icon: const Icon(Icons.forward_10_rounded),
          onPressed: () => controller.skip(MoviePlayerController.skipStep),
        ),
      ],
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({required this.controller, required this.size});

  final MoviePlayerController controller;
  final double size;

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String label;
    if (controller.isCompleted) {
      icon = Icons.replay_rounded;
      label = 'Replay';
    } else if (controller.isPlaying) {
      icon = Icons.pause_rounded;
      label = 'Pause';
    } else {
      icon = Icons.play_arrow_rounded;
      label = 'Play';
    }
    return Tooltip(
      message: label,
      child: Material(
        color: PlayerTheme.accentFill,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        elevation: 6,
        child: InkWell(
          onTap: controller.togglePlay,
          child: SizedBox(
            width: size,
            height: size,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (Widget child, Animation<double> anim) =>
                  ScaleTransition(
                    scale: anim,
                    child: FadeTransition(opacity: anim, child: child),
                  ),
              child: Icon(
                icon,
                key: ValueKey<IconData>(icon),
                size: size * 0.58,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controller, required this.metrics});

  final MoviePlayerController controller;
  final _Metrics metrics;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        metrics.pad,
        0,
        metrics.pad / 2,
        metrics.pad / 2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(right: metrics.pad / 2),
            child: PlayerProgressBar(controller: controller),
          ),
          Row(
            children: <Widget>[
              _TimeLabel(controller: controller),
              const Spacer(),
              VolumeMenuButton(controller: controller),
              SpeedMenuButton(controller: controller),
              if (controller.isPipSupported)
                IconButton(
                  tooltip: 'Picture-in-picture',
                  iconSize: metrics.icon,
                  color: Colors.white,
                  icon: const Icon(Icons.picture_in_picture_alt_rounded),
                  onPressed: controller.enterPip,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeLabel extends StatelessWidget {
  const _TimeLabel({required this.controller});

  final MoviePlayerController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        controller,
        controller.position,
        controller.scrubPosition,
      ]),
      builder: (BuildContext context, Widget? _) {
        final Duration total = controller.duration;

        final Duration shown =
            controller.scrubPosition.value ??
            controller.position.value;

        final bool hours = total.inHours > 0;

        return Text(
          '${PlayerTheme.formatDuration(shown, forceHours: hours)} / '
          '${PlayerTheme.formatDuration(total, forceHours: hours)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            fontFeatures: <FontFeature>[
              FontFeature.tabularFigures(),
            ],
          ),
        );
      },
    );
  }
}
