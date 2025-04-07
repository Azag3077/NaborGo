import 'package:dio/dio.dart';

import '../../models/post.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class PostsController {
  static Future<PaginatedResponse<Post>> getPosts({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/posts',
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, Post.fromJson);
  }

  static Future<ApiResponse<String>> postFeed({
    required String title,
    String? content,
    bool? isUrgent,
    required double latitude,
    required double longitude,
    required String contact,
    List<String> filePaths = const [],
  }) async {
    final files = <MultipartFile>[];

    for (String path in filePaths) {
      final filename = path.split('/').last;
      files.add(await MultipartFile.fromFile(path, filename: filename));
    }

    final data = FormData.fromMap({
      'Files': files,
      'Title': title,
      'Content': content,
      'IsUrgent': isUrgent,
      'Latitude': latitude,
      'Longitude': longitude,
      'contact': contact,
    });

    try {
      final response = await DioClient.dio.post('/posts', data: data);
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
