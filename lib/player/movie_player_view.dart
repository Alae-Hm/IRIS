import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'movie_player_controller.dart';
import 'widgets/player_surface.dart';

/// Register with the app navigator so playback pauses when another page covers
/// the movie detail screen.
final RouteObserver<PageRoute<dynamic>> moviePlayerRouteObserver =
    RouteObserver<PageRoute<dynamic>>();

class MoviePlayerView extends StatefulWidget {
  const MoviePlayerView({
    super.key,
    required this.assetPath,
    this.identity,
    this.title,
    this.restoreOrientations = DeviceOrientation.values,
  });

  final String assetPath;
  final String? identity;
  final String? title;
  final List<DeviceOrientation> restoreOrientations;

  @override
  State<MoviePlayerView> createState() => MoviePlayerViewState();
}

class MoviePlayerViewState extends State<MoviePlayerView> with RouteAware {
  late MoviePlayerController _controller;
  PageRoute<dynamic>? _observedRoute;
  bool _isViewportVisible = false;
  bool _wasInPip = false;
  bool _fullscreenOpenedByPip = false;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  void _createController() {
    _controller = MoviePlayerController(assetPath: widget.assetPath);
    unawaited(_controller.initialize());
    if (_isViewportVisible) _controller.setViewportVisible(true);
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant MoviePlayerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath ||
        oldWidget.identity != widget.identity) {
      _controller.removeListener(_onControllerChanged);
      _controller.dispose();
      _createController();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final nextRoute = route is PageRoute<dynamic> ? route : null;
    if (nextRoute == _observedRoute) return;
    if (_observedRoute != null) {
      moviePlayerRouteObserver.unsubscribe(this);
    }
    _observedRoute = nextRoute;
    if (nextRoute != null) {
      moviePlayerRouteObserver.subscribe(this, nextRoute);
    }
  }

  @override
  void dispose() {
    moviePlayerRouteObserver.unsubscribe(this);
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void setViewportVisible(bool visible) {
    if (_isViewportVisible == visible) return;
    _isViewportVisible = visible;
    _controller.setViewportVisible(visible);
  }

  @override
  void didPushNext() {
    if (!_controller.isFullscreen && !_controller.isInPip) {
      _controller.pauseForNavigation();
    }
  }

  @override
  void didPopNext() => _controller.resumeFromNavigation();

  void _onControllerChanged() {
    if (!mounted) return;
    final isInPip = _controller.isInPip;
    if (isInPip == _wasInPip) return;
    _wasInPip = isInPip;
    if (isInPip && !_controller.isFullscreen) {
      _fullscreenOpenedByPip = true;
      unawaited(_openFullscreen(forceLandscape: false));
    } else if (!isInPip && _fullscreenOpenedByPip) {
      _fullscreenOpenedByPip = false;
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _openFullscreen({required bool forceLandscape}) async {
    if (_controller.isFullscreen) return;
    final navigator = Navigator.of(context);
    _controller.setFullscreen(true);
    try {
      if (forceLandscape) {
        await SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      }
      if (!mounted) return;
      await navigator.push<void>(
        PageRouteBuilder<void>(
          opaque: true,
          transitionDuration: const Duration(milliseconds: 250),
          pageBuilder: (routeContext, animation, secondaryAnimation) =>
              _FullscreenPage(
                controller: _controller,
                title: widget.title,
                onToggleFullscreen: () => Navigator.of(routeContext).maybePop(),
              ),
          transitionsBuilder: (
            routeContext,
            animation,
            secondaryAnimation,
            child,
          ) => FadeTransition(opacity: animation, child: child),
        ),
      );
    } on PlatformException catch (error) {
      _controller.reportError(
        error.message ?? 'Could not change fullscreen settings.',
      );
    } finally {
      if (forceLandscape) {
        await SystemChrome.setPreferredOrientations(widget.restoreOrientations);
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
      _controller.setFullscreen(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.isFullscreen) {
              return const ColoredBox(color: Colors.black);
            }
            return PlayerSurface(
              controller: _controller,
              isFullscreen: false,
              title: widget.title,
              onToggleFullscreen: () =>
                  unawaited(_openFullscreen(forceLandscape: true)),
            );
          },
        ),
      ),
    );
  }
}

class _FullscreenPage extends StatelessWidget {
  const _FullscreenPage({
    required this.controller,
    required this.onToggleFullscreen,
    this.title,
  });

  final MoviePlayerController controller;
  final VoidCallback onToggleFullscreen;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PlayerSurface(
        controller: controller,
        isFullscreen: true,
        title: title,
        onToggleFullscreen: onToggleFullscreen,
      ),
    );
  }
}
