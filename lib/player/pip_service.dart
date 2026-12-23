import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Dart side of the native Android Picture-in-Picture bridge
/// (see android_pip/MainActivity.kt).
///
/// On platforms without the native side (iOS, web, desktop) every call
/// resolves to "unsupported" instead of throwing.
class PipService {
  PipService._();
  static final PipService instance = PipService._();

  static const MethodChannel _channel = MethodChannel('moviemind/pip');
  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  bool _handlerInstalled = false;

  bool get _platformSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Emits `true` when the activity enters PiP and `false` when it leaves.
  Stream<bool> get modeChanges {
    if (_platformSupported && !_handlerInstalled) {
      _handlerInstalled = true;
      _channel.setMethodCallHandler((MethodCall call) async {
        if (call.method == 'pipChanged') {
          _changes.add(call.arguments == true);
        }
      });
    }
    return _changes.stream;
  }

  Future<bool> isSupported() => _invoke('isSupported');

  Future<bool> isInPip() => _invoke('isInPip');

  /// Lets Android enter PiP by itself when the user leaves the app
  /// (home gesture / button). Enabled only while a video is playing.
  Future<bool> setAutoEnter({required bool enabled, required Size videoSize}) =>
      _invoke('setAutoEnter', <String, Object>{
        'enabled': enabled,
        ..._sizeArgs(videoSize),
      });

  Future<bool> enter({required Size videoSize}) =>
      _invoke('enter', _sizeArgs(videoSize));

  Map<String, Object> _sizeArgs(Size size) => <String, Object>{
    'width': size.width.round().clamp(1, 10000),
    'height': size.height.round().clamp(1, 10000),
  };

  Future<bool> _invoke(String method, [Map<String, Object>? args]) async {
    if (!_platformSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(method, args) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('PipService.$method failed: ${e.message}');
      return false;
    }
  }
}
