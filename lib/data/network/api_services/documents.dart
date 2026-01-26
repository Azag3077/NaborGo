import 'package:dio/dio.dart';

import '../../models/documents.dart';
import '../../utils.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class DocumentsService {
  static Future<ApiResponse> uploadDocTypeAndID({
    required DocumentType idType,
    required String frontId,
    required String backId,
    bool? resetStatusToPendingVerification,
  }) async {
    final formData = FormData.fromMap({
      'IdentificationType': idType.serverName,
      'FrontIdentificationDocumentFile': await multipartFile(frontId),
      'BackIdentificationDocumentFile': await multipartFile(backId),
      if (resetStatusToPendingVerification != null)
        'ResetStatusToPendingVerification': resetStatusToPendingVerification,
    });

    try {
      await DioClient.dio.post('/documents', data: formData);
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<Document?> getDocuments() async {
    try {
      final response = await DioClient.dio.get('/documents/me');
      return Document.fromJson(response.data);
    } on DioException catch (err) {
      final error = err.error as ApiError;
      if (error.errorType == 'NotFound') return null;

      rethrow;
    }
  }

  static Future<ApiResponse> documentsBvn(
    String bvn, {
    bool? resetStatusToPendingVerification,
  }) async {
    try {
      await DioClient.dio.put('/documents/me/bvn', data: {
        'bvn': bvn,
        if (resetStatusToPendingVerification != null)
          'ResetStatusToPendingVerification': resetStatusToPendingVerification,
      });
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse> documentsPhoto(
    String filePath, {
    bool? resetStatusToPendingVerification,
  }) async {
    final formData = FormData.fromMap({
      'PhotoFile': await multipartFile(filePath),
      if (resetStatusToPendingVerification != null)
        'ResetStatusToPendingVerification': resetStatusToPendingVerification,
    });

    try {
      await DioClient.dio.put('/documents/me/photo', data: formData);
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }
}
