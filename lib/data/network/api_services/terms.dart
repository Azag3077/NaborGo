import 'package:dio/dio.dart';

import '../../utils.dart';
import '../api_response.dart';
import '../dio_client.dart';

class TermsStatus {
  final String acceptedVersion;
  final String currentVersion;
  final bool requiresUpdate;
  final DateTime effectiveDate;

  const TermsStatus({
    required this.acceptedVersion,
    required this.currentVersion,
    required this.requiresUpdate,
    required this.effectiveDate,
  });

  factory TermsStatus.fromJson(Map<String, dynamic> json) {
    return TermsStatus(
      acceptedVersion: json['acceptedVersion'] ?? '',
      currentVersion: json['currentVersion'] ?? '',
      requiresUpdate: json['requiresUpdate'] ?? false,
      effectiveDate: DateTime.parse(json['effectiveDate']),
    );
  }

  bool get isEffectiveDatePassed => DateTime.now().isAfter(effectiveDate);
  
  bool get mustUpdateNow => requiresUpdate && isEffectiveDatePassed;
}

abstract class TermsController {
  /// Get terms status for customer
  static Future<ApiResponse<TermsStatus>> getCustomerTermsStatus() async {
    try {
      final response = await DioClient.dio.get('/customers/me/terms');
      final termsStatus = TermsStatus.fromJson(response.data);
      return ApiResponse(data: termsStatus);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  /// Get terms status for vendor
  static Future<ApiResponse<TermsStatus>> getVendorTermsStatus() async {
    try {
      final response = await DioClient.dio.get('/vendors/me/terms');
      final termsStatus = TermsStatus.fromJson(response.data);
      return ApiResponse(data: termsStatus);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  /// Accept/Update customer terms
  static Future<ApiResponse<bool>> acceptCustomerTerms() async {
    try {
      await DioClient.dio.put('/customers/me/terms');
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  /// Accept/Update vendor terms
  static Future<ApiResponse<bool>> acceptVendorTerms() async {
    try {
      await DioClient.dio.put('/vendors/me/terms');
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
