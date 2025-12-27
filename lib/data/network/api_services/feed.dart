import 'package:dio/dio.dart';

import '../../../core/extensions/string.dart';
import '../../models/feed.dart';
import '../../models/vendor_service.dart';
import '../../utils.dart';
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

  static Future<ApiResponse<PostDetails>> getById({
    required int id,
    required String userId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response =
          await DioClient.dio.get('/sharable/posts/$id', queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
      });
      return ApiResponse(data: PostDetails.fromJson(response.data, userId));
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
    ProgressCallback? onUploadProgress,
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
        final file = await multipartFile(path);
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
        onSendProgress: onUploadProgress,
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
    required double? latitude,
    required double? longitude,
  }) async {
    const path = '/posts/suggest-service';
    final data = {
      'title': title,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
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
    required int? offerId,
    required String? response,
    required num? price,
  }) async {
    final data = FormData.fromMap({
      if (offerId == null) 'PostId': id else 'Id': offerId,
      if (price != null) 'Price': price,
      if (response?.isNotEmpty ?? false) 'Response': response,
    });

    try {
      final response = await DioClient.dio.request(
        '/post-offers',
        data: data,
        options: Options(
          method: offerId == null ? 'post' : 'put',
        ),
      );
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> deletePostOrOffer(
    int id,
    bool isPost,
  ) async {
    final path = isPost ? '/posts' : '/post-offers';
    try {
      await DioClient.dio.delete(path, queryParameters: {'id': id});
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

  static Future<PostDetails> getSharedPostDetails(int id) async {
    final response = await DioClient.dio.get('/sharable/posts/$id');
    return PostDetails.fromJson(response.data);
  }
}
