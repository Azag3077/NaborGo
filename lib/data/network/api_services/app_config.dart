import 'package:dio/dio.dart';

import '../../models/app_version.dart';
import '../../utils.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class AppConfigService {
  /// Check app version and get update requirements
  /// 
  /// [currentVersion] - Current app version (e.g., "1.0.1")
  /// [platform] - Platform name: "iOS" or "Android"
  static Future<ApiResponse<AppVersionStatus>> checkVersion({
    required String currentVersion,
    required String platform,
  }) async {
    try {
      final response = await DioClient.dio.post(
        '/app-versions/check',
        data: {
          'platform': platform,
          'currentVersion': currentVersion,
        },
      );
      final versionStatus = AppVersionStatus.fromJson(response.data);
      return ApiResponse(data: versionStatus);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
