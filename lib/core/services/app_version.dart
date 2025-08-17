import 'package:flutter/services.dart';

class AppInfo {
  static const _channel = MethodChannel('app_info');

  static Future<String> get version async =>
      await _channel.invokeMethod('getVersion');

  static Future<String> get buildNumber async =>
      await _channel.invokeMethod('getBuildNumber');
}
