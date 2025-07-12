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
  }) async {
    final formData = FormData.fromMap({
      'IdentificationType': idType.serverName,
      'FrontIdentificationDocumentFile': await multipartFile(frontId),
      'BackIdentificationDocumentFile': await multipartFile(backId),
    });

    try {
      await DioClient.dio.post('/documents', data: formData);
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse<Document?>> getDocuments() async {
    try {
      final response = await DioClient.dio.get('/documents/me');
      return ApiResponse(data: Document.fromJson(response.data));
    } on DioException catch (err){
      final error = err.error as ApiError;
      if (error.errorType == 'NotFound') return ApiResponse();

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse> documentsBvn(String bvn) async {
    try {
      await DioClient.dio.put('/documents/me/bvn', data: {'bvn': bvn});
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse> documentsPhoto(String filePath) async {
    final formData = FormData.fromMap({
      'PhotoFile': await multipartFile(filePath),
    });

    try {
      await DioClient.dio.put('/documents/me/photo', data: formData);
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }
}
