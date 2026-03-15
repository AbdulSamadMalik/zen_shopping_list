import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:universal_io/universal_io.dart' show Platform;

Future<int?> getAndroidSdkVersion() async {
  if (Platform.isAndroid && !kIsWeb) {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.version.sdkInt;
  }

  return null;
}

Future<bool> testAndroidSdkVersion(Function(int) condition) async {
  if (!Platform.isAndroid) return false;

  final version = await getAndroidSdkVersion();

  if (version == null) return false;

  return condition(version);
}
