import 'package:dio/dio.dart';

import '../../../core/extensions/string.dart';
import '../../models/feed.dart';
import '../../models/vendor_service.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class FeedController {
  static Future<PaginatedResponse<PostDetails>> getAllFeeds({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
    required List<String> filterKeys,
    double? longitude,
    double? latitude,
    String? userId,
  }) async {
    final response = await DioClient.dio.get(
      '/posts',
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
        if (filterKeys.isNotEmpty) 'sortTypes': filterKeys,
        'Longitude': longitude,
        'Latitude': latitude,
      },
    );

    return PaginatedResponse.fromJson(
      response.data,
      (json) => PostDetails.fromJson(json, userId),
    );
  }

  static Future<PaginatedResponse<UserFeed>> getAllUserFeeds({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/posts/me',
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, UserFeed.fromJson);
  }

  static Future<PaginatedResponse<UserResponse>> getAllUserResponses1({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/posts/me',
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, UserResponse.fromJson);
  }

  static Future<PaginatedResponse<FeedResponse>> getAllUserResponses({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/post-offers/me',
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, FeedResponse.fromJson);
  }

  static Future<PaginatedResponse<UserFeedResponse>> getAllUserResponsesOnFeed({
    required int id,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/post-offers',
      queryParameters: {
        'PostId': id,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, UserFeedResponse.fromJson);
  }

  static Future<ApiResponse<PostDetails>> getById({
    required int id,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response =
          await DioClient.dio.get('/sharable/posts/$id', queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
      });
      return ApiResponse(data: PostDetails.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<(int, String)?>> postFeed({
    int? id,
    required String title,
    required String content,
    bool? isUrgent,
    double? latitude,
    double? longitude,
    List<String> filePaths = const [],
  }) async {
    final data = FormData.fromMap({
      'Id': id,
      'Title': title,
      'IsUrgent': isUrgent,
      'Latitude': latitude,
      'Longitude': longitude,
    });

    if (content.isNotEmpty) {
      data.fields.add(MapEntry('Content', content));
    }

    final key = id == null ? 'Files' : 'NewFiles';

    for (String path in filePaths) {
      if (path.isUrl) {
        data.fields.add(MapEntry('CurrentFileUris', path));
      } else {
        final filename = path.split('/').last;
        final file = await MultipartFile.fromFile(path, filename: filename);
        data.files.add(MapEntry(key, file));
      }
    }

    try {
      final response = await DioClient.dio.request(
        '/posts',
        data: data,
        options: Options(
          method: id == null ? 'post' : 'put',
        ),
      );

      if (id != null) return ApiResponse();

      final postId = response.data['id'];
      final address = response.data['address'];
      return ApiResponse(data: (postId, address));
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<SuggestedVendors?>> getSuggestedVendors({
    required String title,
    required String content,
    required double latitude,
    required double longitude,
  }) async {
    const path = '/posts/suggest-service';
    final data = {
      'title': title,
      'latitude': latitude,
      'longitude': longitude,
    };

    if (content.isNotEmpty) data['Content'] = content;

    try {
      final response = await DioClient.dio.post(path, data: data);

      if (response.data is! Map) return ApiResponse();

      return ApiResponse(data: SuggestedVendors.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<String>> offerFeed({
    required int id,
    required String response,
    required String price,
  }) async {
    final data = FormData.fromMap({
      'PostId': id,
      'Response': response,
      'Price': price,
    });

    if (response.isNotEmpty) {
      data.fields.add(MapEntry('Response', response));
    }

    try {
      final response = await DioClient.dio.post('/post-offers', data: data);
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> deleteFeed(int id) async {
    try {
      await DioClient.dio.delete('/posts', queryParameters: {'id': id});
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> spamFeed(int id, int type) async {
    try {
      const spamTypes = [
        'Scam',
        'UnrelatedToPlatform',
        'Others',
      ];
      final data = {'postId': id, 'spamType': spamTypes[type]};
      await DioClient.dio.post('/spam-posts', data: data);
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
