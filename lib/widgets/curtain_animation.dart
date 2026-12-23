
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/chat_mood_provider.dart';

class CurtainIntroScope extends InheritedWidget {
  final double progress;

  const CurtainIntroScope({
    super.key,
    required this.progress,
    required super.child,
  });

  static double progressOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CurtainIntroScope>()
          ?.progress ??
      1;

  static double phase(double progress, double start, double end) {
    if (end <= start) return progress >= end ? 1 : 0;
    return ((progress - start) / (end - start))
        .clamp(0, 1)
        .toDouble();
  }

  @override
  bool updateShouldNotify(CurtainIntroScope oldWidget) =>
      progress != oldWidget.progress;
}

class CurtainAnimation extends StatefulWidget {
  final Widget child;

  const CurtainAnimation({
    super.key,
    required this.child,
  });

  @override
  State<CurtainAnimation> createState() =>
      _CurtainAnimationState();
}

class _CurtainAnimationState extends State<CurtainAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  bool _finished = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_started) {
      _started = true;
      _startAnimation();
    }
  }

  Future<void> _startAnimation() async {
    await precacheImage(
      const AssetImage('assets/images/red.png'),
      context,
    );

    if (!mounted || _finished) return;

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted || _finished) return;

    _controller.forward().whenComplete(_finish);
  }

  void _finish() {
    if (!mounted || _finished) return;

    _controller.stop();

    setState(() {
      _finished = true;
    });

    context.read<ChatMoodProvider>().terminerIntroduction();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _progress,
          child: widget.child,
          builder: (context, child) => CurtainIntroScope(
            progress: _finished ? 1 : _progress.value,
            child: child!,
          ),
        ),

        if (!_finished)
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final panelWidth = width / 2;

              return AnimatedBuilder(
                animation: _progress,
                builder: (context, child) {
                  final offset =
                      panelWidth * _progress.value;

                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      // Rideau gauche
                      Positioned(
                        left: -offset,
                        top: 0,
                        width: panelWidth,
                        height: height,
                        child: IgnorePointer(
                          child: _CurtainPanel(
                            fullWidth: width,
                            height: height,
                            alignment: Alignment.centerLeft,
                          ),
                        ),
                      ),

                      // Rideau droit
                      Positioned(
                        right: -offset,
                        top: 0,
                        width: panelWidth,
                        height: height,
                        child: IgnorePointer(
                          child: _CurtainPanel(
                            fullWidth: width,
                            height: height,
                            alignment: Alignment.centerRight,
                          ),
                        ),
                      ),

                      // Bouton Skip
Positioned(
  bottom: 30,
  right: 35,
  child: TextButton(
    onPressed: _finish,
    style: TextButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: Colors.transparent,
      overlayColor: Colors.white10,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
    ),
    child: const Text(
      'Skip',
      style: TextStyle(
        fontFamily: 'Georgia',
        fontSize: 18,
        fontWeight: FontWeight.w400,
        letterSpacing: 2,
        color: Colors.white,
      ),
    ),
  ),
),
                    ],
                  );
                },
              );
            },
          ),
      ],
    );
  }
}


class _CurtainPanel extends StatelessWidget {
  final double fullWidth;
  final double height;
  final Alignment alignment;

  const _CurtainPanel({
    required this.fullWidth,
    required this.height,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: ClipRect(
        child: OverflowBox(
          alignment: alignment,
          minWidth: fullWidth,
          maxWidth: fullWidth,
          minHeight: height,
          maxHeight: height,
          child: Image.asset(
            'assets/images/red.png',
            width: fullWidth,
            height: height,
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}
