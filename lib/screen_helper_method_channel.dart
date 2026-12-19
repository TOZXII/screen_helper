import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'screen_helper_platform_interface.dart';

/// An implementation of [ScreenHelperPlatform] that uses method channels.
///
/// Only Android and iOS have a native implementation. On other platforms,
/// such as web, Windows, macOS and Linux, the methods throw an
/// [UnsupportedError] instead of a [MissingPluginException].
class MethodChannelScreenHelper extends ScreenHelperPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('screen_helper');

  /// Fetches the screen size in inches (width and height).
  @override
  Future<Map<String, double>?> getScreenSizeInInches() async {
    return _toDimensions(await _invoke('getScreenSizeInInches'));
  }

  /// Fetches the screen resolution in pixels (width and height).
  @override
  Future<Map<String, double>?> getScreenResolution() async {
    return _toDimensions(await _invoke('getScreenResolution'));
  }

  Future<Map<dynamic, dynamic>?> _invoke(String method) async {
    try {
      return await methodChannel.invokeMethod<Map<dynamic, dynamic>>(method);
    } on MissingPluginException {
      // On Android and iOS a missing plugin is a setup problem, so keep the
      // original error. Elsewhere the platform itself is not supported.
      if (_hasNativeImplementation) rethrow;
      throw UnsupportedError(
          'screen_helper can measure the screen only on Android and iOS, '
          'not on $_platformName.');
    }
  }

  static bool get _hasNativeImplementation =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static String get _platformName =>
      kIsWeb ? 'web' : defaultTargetPlatform.name;

  static Map<String, double>? _toDimensions(Map<dynamic, dynamic>? result) {
    if (result == null) return null;
    return {
      'width': (result['width'] as num).toDouble(),
      'height': (result['height'] as num).toDouble(),
    };
  }
}
