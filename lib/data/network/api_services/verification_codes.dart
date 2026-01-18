import 'package:dio/dio.dart';

import '../../network/dio_client.dart';
import '../api_response.dart';
import '../constants.dart';

enum PhoneVerificationMode {
  sms(1),
  whatsapp(2);

  const PhoneVerificationMode(this.value);
  final int value;
}

class VerificationCodesController {
  Future<ApiResponse<int>> create({
    required String userName,
    required bool isEmail,
    required bool forNewUser,
    PhoneVerificationMode phoneVerificationMode = PhoneVerificationMode.sms,
  }) async {
    try {
      var endpoint = forNewUser ? 'new-user' : 'existing-user';
      final response = await DioClient.dio.post(
        '$verificationCodes/$endpoint',
        data: {
          'userName': userName,
          'verificationType': isEmail ? 2 : 1,
          if (!isEmail) 'phoneVerificationMode': phoneVerificationMode.value,
        },
      );
      
      // Extract CodeMinutesToExpire from response and convert to seconds
      final codeMinutesToExpire = response.data['codeMinutesToExpire'] as int? ?? 5;
      final expirationSeconds = codeMinutesToExpire * 60;
      
      return ApiResponse(data: expirationSeconds);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  Future<ApiResponse<bool>> validate({
    required String code,
    required String userName,
    required bool forNewUser
  }) async {
    try {
      var endpoint = forNewUser ? 'validate-new-user' : 'validate-existing-user';
      final response = await DioClient.dio.post(
        '$verificationCodes/$endpoint',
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
