import 'package:flutter/services.dart';

class AppInfo {
  const AppInfo({
    required this.version,
    required this.buildNumber,
  });

  final String version;
  final String buildNumber;

  static const _channel = MethodChannel('app_info');

  static Future<String> get _version async =>
      await _channel.invokeMethod('getVersion');

  static Future<String> get _buildNumber async =>
      await _channel.invokeMethod('getBuildNumber');

  /// Fetch version + build number at once
  static Future<AppInfo> get() async => AppInfo(
    version: await _version,
    buildNumber: await _buildNumber,
  );
}
