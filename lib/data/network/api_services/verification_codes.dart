import 'package:dio/dio.dart';

import '../../network/dio_client.dart';
import '../api_response.dart';
import '../constants.dart';

class VerificationCodesController {
  Future<ApiResponse<bool>> create({
    required String userName,
    required bool isEmail,
  }) async {
    try {
      await DioClient.dio.post(
        verificationCodes,
        data: {
          'userName': userName,
          'verificationType': isEmail ? 2 : 1,
        },
      );
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  Future<ApiResponse<bool>> validate({
    required String code,
    required String userName,
  }) async {
    try {
      final response = await DioClient.dio.post(
        '$verificationCodes/validate',
        data: {
          'code': code,
          'userName': userName,
        },
      );

      return ApiResponse(data: response.data['isValid'] == true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
