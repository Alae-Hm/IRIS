import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../movie_player_controller.dart';

enum _Side { back, forward }

/// Tap to toggle controls; double-tap left/right to skip 10s with a
/// temporary indicator. While the indicator is showing, extra single taps on
/// the same side keep skipping (YouTube-style).
class PlayerGestureLayer extends StatefulWidget {
  const PlayerGestureLayer({super.key, required this.controller});

  final MoviePlayerController controller;

  @override
  State<PlayerGestureLayer> createState() => _PlayerGestureLayerState();
}

class _PlayerGestureLayerState extends State<PlayerGestureLayer> {
  static const Duration _window = Duration(milliseconds: 700);

  _Side? _activeSide;
  int _seconds = 0;
  Timer? _resetTimer;

  void _skip(_Side side) {
    if (_activeSide == side) {
      _seconds += MoviePlayerController.skipStep.inSeconds;
    } else {
      _seconds = MoviePlayerController.skipStep.inSeconds;
    }
    widget.controller.skip(
      side == _Side.back
          ? -MoviePlayerController.skipStep
          : MoviePlayerController.skipStep,
    );
    _resetTimer?.cancel();
    _resetTimer = Timer(_window, () {
      if (mounted) setState(() => _activeSide = null);
    });
    setState(() => _activeSide = side);
  }

  void _tap(_Side side) {
    if (_activeSide == side) {
      _skip(side);
    } else {
      widget.controller.toggleControls();
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: _half(_Side.back)),
        Expanded(child: _half(_Side.forward)),
      ],
    );
  }

  Widget _half(_Side side) {
    final bool active = _activeSide == side;
    final bool back = side == _Side.back;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tap(side),
          onDoubleTap: () => _skip(side),
        ),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x33FFFFFF),
                borderRadius: BorderRadius.horizontal(
                  left: back ? Radius.zero : const Radius.circular(220),
                  right: back ? const Radius.circular(220) : Radius.zero,
                ),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    back
                        ? Icons.fast_rewind_rounded
                        : Icons.fast_forward_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_seconds seconds',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
