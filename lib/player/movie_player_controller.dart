import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import 'pip_service.dart';

enum PlayerStatus { loading, ready, error }

/// All playback logic and player state. Contains no widgets.
///
/// * Coarse state (playing, speed, volume, controls visibility, ...) uses
///   [notifyListeners].
/// * High-frequency state (position, buffered, scrub) uses [ValueNotifier]s so
///   only the progress bar and time label rebuild on every tick.
///
/// One instance owns one [VideoPlayerController] for its whole life. It is
/// shared (never recreated) between the inline view and the fullscreen page.
class MoviePlayerController extends ChangeNotifier with WidgetsBindingObserver {
  MoviePlayerController({
    required this.assetPath,
    PipService? pip,
    this.autoHideDelay = const Duration(seconds: 3),
  }) : _pip = pip ?? PipService.instance,
       _video = VideoPlayerController.asset(assetPath);

  static const List<double> speeds = <double>[
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0,
  ];
  static const Duration skipStep = Duration(seconds: 10);

  final String assetPath;
  final Duration autoHideDelay;
  final PipService _pip;
  final VideoPlayerController _video;

  /// Underlying controller, exposed only so the UI can build `VideoPlayer`.
  VideoPlayerController get video => _video;

  // High-frequency state.
  final ValueNotifier<Duration> position = ValueNotifier<Duration>(
    Duration.zero,
  );
  final ValueNotifier<Duration> buffered = ValueNotifier<Duration>(
    Duration.zero,
  );
  final ValueNotifier<Duration?> scrubPosition = ValueNotifier<Duration?>(null);

  // Coarse state.
  PlayerStatus status = PlayerStatus.loading;
  String? errorMessage;
  Duration duration = Duration.zero;
  bool isPlaying = false;
  bool isBuffering = false;
  bool isCompleted = false;
  double speed = 1.0;
  double volume = 0.0;
  bool controlsVisible = true;
  bool isScrubbing = false;
  bool isFullscreen = false;
  bool isPipSupported = false;
  bool isInPip = false;

  double _lastAudibleVolume = 0.8;
  int _controlHolds = 0;
  Timer? _hideTimer;
  Future<void>? _initFuture;
  StreamSubscription<bool>? _pipSub;
  AppLifecycleState? _lifecycle;
  bool _resumeOnForeground = false;
  bool _resumeOnRoute = false;
  bool _isViewportVisible = false;
  bool _userPaused = false;
  bool _disposed = false;

  bool get isReady => status == PlayerStatus.ready;
  bool get isMuted => volume == 0;

  double get aspectRatio {
    final double r = _video.value.aspectRatio;
    return r.isFinite && r > 0 ? r : 16 / 9;
  }

  Size get videoSize {
    final Size s = _video.value.size;
    return s.isEmpty ? const Size(16, 9) : s;
  }

  // ---------------------------------------------------------------- init

  Future<void> initialize() => _initFuture ??= _initialize();

  Future<void> _initialize() async {
    WidgetsBinding.instance.addObserver(this);
    _video.addListener(_onVideoValue);
    try {
      await _video.initialize();
      if (_disposed) return;
      await _video.setLooping(false);
      await _video.setVolume(volume);
      duration = _video.value.duration;

debugPrint('Vidéo : $assetPath');
debugPrint('Durée totale : ${duration.inMilliseconds} ms');

status = PlayerStatus.ready;
      isPipSupported = await _pip.isSupported();
      if (_disposed) return;
      _pipSub = _pip.modeChanges.listen(_onPipChanged);
      if (_isViewportVisible && !_userPaused) await play();
    } catch (e, st) {
      debugPrint('MoviePlayerController init failed: $e\n$st');
      if (_disposed) return;
      status = PlayerStatus.error;
      errorMessage = 'This video could not be loaded.';
    }
    _notify();
  }

  // ------------------------------------------------------------ playback

  Future<void> play() async {
    if (!isReady) return;
    final success = await _guard(() async {
      if (_video.value.isCompleted) await _video.seekTo(Duration.zero);
      await _video.play();
    });
    if (success) _scheduleAutoHide();
  }

  Future<void> pause() async {
    if (!isReady) return;
    await _guard(_video.pause);
  }

  Future<void> togglePlay() async {
    if (isPlaying) {
      _userPaused = true;
      await pause();
    } else {
      _userPaused = false;
      await play();
    }
  }

  void setViewportVisible(bool visible) {
    if (_disposed || _isViewportVisible == visible) return;
    _isViewportVisible = visible;
    if (!isReady || isFullscreen || isInPip) return;
    if (!visible) {
      if (isPlaying) unawaited(pause());
    } else if (!_userPaused && !isPlaying) {
      unawaited(play());
    }
  }

  void pauseForNavigation() {
    if (_disposed || isFullscreen || isInPip) return;
    _resumeOnRoute = isPlaying;
    if (_resumeOnRoute) unawaited(pause());
  }

  void resumeFromNavigation() {
    if (!_resumeOnRoute) return;
    _resumeOnRoute = false;
    if (_isViewportVisible && !_userPaused) unawaited(play());
  }

  Future<void> seekTo(Duration target) async {
    if (!isReady) return;
    final Duration clamped = _clamp(target);
    position.value = clamped; // optimistic: keeps rapid skips accumulating
    final success = await _guard(() => _video.seekTo(clamped));
    if (success) {
      _scheduleAutoHide();
    } else {
      position.value = _clamp(_video.value.position);
    }
  }

  Future<void> skip(Duration delta) => seekTo(position.value + delta);

  Future<void> setSpeed(double value) async {
    if (!isReady) return;
    if (!await _guard(() => _video.setPlaybackSpeed(value))) return;
    speed = value;
    _notify();
    _scheduleAutoHide();
  }

  Future<void> setVolume(double value) async {
    final double v = value.clamp(0.0, 1.0).toDouble();
    volume = v;
    if (v > 0) _lastAudibleVolume = v;
    _notify();
    if (isReady && !await _guard(() => _video.setVolume(v))) {
      volume = _video.value.volume;
      _lastAudibleVolume = volume > 0 ? volume : _lastAudibleVolume;
      _notify();
    }
  }

  Future<void> toggleMute() {
    if (isMuted) {
      return setVolume(_lastAudibleVolume > 0 ? _lastAudibleVolume : 0.7);
    }
    _lastAudibleVolume = volume;
    return setVolume(0);
  }

  // --------------------------------------------------------------- scrub

  void beginScrub() {
    isScrubbing = true;
    scrubPosition.value = position.value;
    _hideTimer?.cancel();
    _notify();
  }

  void updateScrub(Duration value) => scrubPosition.value = _clamp(value);

  Future<void> endScrub() async {
    final Duration? target = scrubPosition.value;
    isScrubbing = false;
    scrubPosition.value = null;
    _notify();
    if (target != null) await seekTo(target);
  }

  // ------------------------------------------------------------ controls

  bool get _canAutoHide =>
      isPlaying &&
      !isScrubbing &&
      _controlHolds == 0 &&
      !isCompleted &&
      !isInPip;

  void showControls() {
    if (_disposed) return;
    if (!controlsVisible) {
      controlsVisible = true;
      notifyListeners();
    }
    _scheduleAutoHide();
  }

  void toggleControls() {
    if (controlsVisible && _canAutoHide) {
      _hideTimer?.cancel();
      controlsVisible = false;
      _notify();
    } else {
      showControls();
    }
  }

  /// Keeps controls on screen while a popup menu is open.
  void holdControls() {
    _controlHolds++;
    _hideTimer?.cancel();
    showControls();
  }

  void releaseControls() {
    _controlHolds = math.max(0, _controlHolds - 1);
    _scheduleAutoHide();
  }

  void _scheduleAutoHide() {
    _hideTimer?.cancel();
    if (_disposed || !controlsVisible || !_canAutoHide) return;
    _hideTimer = Timer(autoHideDelay, () {
      if (_disposed || !_canAutoHide) return;
      controlsVisible = false;
      notifyListeners();
    });
  }

  // ---------------------------------------------------------- fullscreen

  void setFullscreen(bool value) {
    if (isFullscreen == value) return;
    isFullscreen = value;
    controlsVisible = true;
    _scheduleAutoHide();
    _notify();
  }

  // ----------------------------------------------------------------- PiP

  Future<bool> enterPip() async {
    if (!isReady || !isPipSupported) return false;
    final entered = await _pip.enter(videoSize: videoSize);
    if (!entered) reportError('Picture-in-picture could not be started.');
    return entered;
  }

  void reportError(String message) {
    if (_disposed) return;
    errorMessage = message;
    notifyListeners();
  }

  void _onPipChanged(bool inPip) {
    if (_disposed) return;
    isInPip = inPip;
    if (inPip) {
      _hideTimer?.cancel();
      controlsVisible = false;
    } else {
      controlsVisible = true;
      _scheduleAutoHide();
    }
    notifyListeners();
  }

  Future<void> _syncPipAutoEnter() async {
    if (!isReady || !isPipSupported) return;
    await _pip.setAutoEnter(enabled: isPlaying, videoSize: videoSize);
  }

  // ------------------------------------------------------------ lifecycle

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (_disposed || !isReady) return;
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      unawaited(_onBackgrounded());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_onForegrounded());
    }
  }

  Future<void> _onBackgrounded() async {
    // In PiP the activity is only "inactive", but double-check natively so a
    // device that reports `paused` in PiP keeps playing.
    if (await _pip.isInPip()) return;
    if (_disposed || _lifecycle != AppLifecycleState.paused) return;
    _resumeOnForeground = isPlaying;
    await pause();
  }

  Future<void> _onForegrounded() async {
    if (!_resumeOnForeground) return;
    _resumeOnForeground = false;
    await play();
  }

  // ------------------------------------------------------ video listener

  void _onVideoValue() {
  if (_disposed) return;

  final VideoPlayerValue value = _video.value;

  if (value.hasError) {
    if (status != PlayerStatus.error) {
      status = PlayerStatus.error;
      errorMessage = value.errorDescription ?? 'Playback error.';
      notifyListeners();
    }
    return;
  }

  if (!value.isInitialized) return;

  bool changed = false;

  // Actualisation de la durée totale.
  if (duration != value.duration) {
    duration = value.duration;
    changed = true;
  }

  // Actualisation du temps écoulé.
  position.value = _clamp(value.position);
  buffered.value = _bufferedEnd(value);

  if (isPlaying != value.isPlaying) {
    isPlaying = value.isPlaying;
    changed = true;
    unawaited(_syncPipAutoEnter());
  }

  if (isBuffering != value.isBuffering) {
    isBuffering = value.isBuffering;
    changed = true;
  }

  if (isCompleted != value.isCompleted) {
    isCompleted = value.isCompleted;
    changed = true;
  }

  if (changed) {
    if (!isPlaying || isCompleted) {
      controlsVisible = !isInPip;
    }

    _scheduleAutoHide();
    notifyListeners();
  }
}
  Duration _bufferedEnd(VideoPlayerValue v) {
    final Duration pos = v.position;
    for (final DurationRange r in v.buffered) {
      if (r.start <= pos && pos <= r.end) return r.end;
    }
    return v.buffered.isEmpty ? pos : v.buffered.last.end;
  }

  Duration _clamp(Duration d) {
    if (d < Duration.zero) return Duration.zero;
    if (d > duration) return duration;
    return d;
  }

  Future<bool> _guard(Future<void> Function() action) async {
    try {
      await action();
      if (errorMessage != null && isReady) {
        errorMessage = null;
        _notify();
      }
      return true;
    } catch (e, st) {
      debugPrint('MoviePlayerController action failed: $e\n$st');
      if (!_disposed) {
        errorMessage = 'A playback control could not be applied.';
        controlsVisible = true;
        _hideTimer?.cancel();
        notifyListeners();
      }
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _pipSub?.cancel();
    unawaited(_pip.setAutoEnter(enabled: false, videoSize: const Size(16, 9)));
    _video.removeListener(_onVideoValue);
    // Never dispose the native player while initialize() is still running.
    final Future<void>? init = _initFuture;
    unawaited(() async {
      if (init != null) await init;
      await _video.dispose();
    }());
    position.dispose();
    buffered.dispose();
    scrubPosition.dispose();
    super.dispose();
  }
}
