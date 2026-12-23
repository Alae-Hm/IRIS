import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../movie_player_controller.dart';
import '../player_theme.dart';

/// Seek bar: buffered track, animated played track, draggable thumb and a
/// time bubble while scrubbing.
class PlayerProgressBar extends StatelessWidget {
  const PlayerProgressBar({super.key, required this.controller});

  final MoviePlayerController controller;

  Duration _positionAt(double dx, double width) {
    if (width <= 0) return Duration.zero;
    final double fraction = (dx / width).clamp(0.0, 1.0).toDouble();
    return Duration(
      milliseconds: (controller.duration.inMilliseconds * fraction).round(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        return Semantics(
          label: 'Seek bar',
          onIncrease: () => controller.skip(MoviePlayerController.skipStep),
          onDecrease: () => controller.skip(-MoviePlayerController.skipStep),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (TapUpDetails d) =>
                controller.seekTo(_positionAt(d.localPosition.dx, width)),
            onHorizontalDragStart: (DragStartDetails d) {
              controller.beginScrub();
              controller.updateScrub(_positionAt(d.localPosition.dx, width));
            },
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                controller.updateScrub(_positionAt(d.localPosition.dx, width)),
            onHorizontalDragEnd: (_) => controller.endScrub(),
            onHorizontalDragCancel: controller.endScrub,
            child: SizedBox(
              height: 32,
              child: _ProgressTrack(controller: controller, width: width),
            ),
          ),
        );
      },
    );
  }
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.controller, required this.width});

  final MoviePlayerController controller;
  final double width;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        controller,
        controller.position,
        controller.buffered,
        controller.scrubPosition,
      ]),
      builder: (BuildContext context, Widget? _) {
        final int totalMs = controller.duration.inMilliseconds;
        double fractionOf(Duration d) => totalMs == 0
            ? 0
            : (d.inMilliseconds / totalMs).clamp(0.0, 1.0).toDouble();

        final Duration? scrub = controller.scrubPosition.value;
        final bool scrubbing = scrub != null;
        final double played = fractionOf(scrub ?? controller.position.value);
        final double buffered = math.max(
          fractionOf(controller.buffered.value),
          played,
        );
        final double trackHeight = scrubbing ? 6 : 4;
        final double thumb = scrubbing ? 18 : 12;

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: <Widget>[
            _bar(1, trackHeight, Colors.white24),
            _bar(buffered, trackHeight, Colors.white38),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: played),
              duration: scrubbing
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              builder: (BuildContext context, double value, Widget? _) {
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: <Widget>[
                    _bar(value, trackHeight, PlayerTheme.accent),
                    Positioned(
                      left: value * width - thumb / 2,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        width: thumb,
                        height: thumb,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(color: Color(0x66000000), blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            if (scrubbing)
              Positioned(
                left: (played * width - 28)
                    .clamp(0.0, math.max(0.0, width - 56))
                    .toDouble(),
                bottom: 30,
                child: _TimeBubble(
                  text: PlayerTheme.formatDuration(
                    scrub,
                    forceHours: controller.duration.inHours > 0,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _bar(double fraction, double height, Color color) {
    return Container(
      height: height,
      width: width * fraction,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height),
      ),
    );
  }
}

class _TimeBubble extends StatelessWidget {
  const _TimeBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: PlayerTheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
