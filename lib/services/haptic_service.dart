import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:shopping_list_flutter/utils/android.dart'
    show testAndroidSdkVersion;
import 'package:universal_io/universal_io.dart' show Platform;

class HapticService {
  static const _channel = MethodChannel(
    'com.example.shopping_list_flutter/android_haptic',
  );

  static bool _isSafeToUseHaptic = false;

  static Future<void> initialize() async {
    _isSafeToUseHaptic =
        Platform.isAndroid &&
        await testAndroidSdkVersion((version) => version >= 30);

    debugPrint('HapticService initialize');
  }

  static Future<void> toggleOff() async {
    try {
      if (_isSafeToUseHaptic) {
        await _channel.invokeMethod('performHaptic', {'type': 'toggleOff'});
      } else {
        await HapticFeedback.lightImpact(); // fallback
      }
    } catch (_) {}
  }

  static Future<void> toggleOn() async {
    try {
      if (_isSafeToUseHaptic) {
        await _channel.invokeMethod('performHaptic', {'type': 'toggleOn'});
      } else {
        await HapticFeedback.mediumImpact(); // fallback
      }
    } catch (_) {}
  }
}
