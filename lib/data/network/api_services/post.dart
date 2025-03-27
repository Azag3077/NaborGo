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
}
