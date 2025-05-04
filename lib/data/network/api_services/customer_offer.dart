import 'package:dio/dio.dart';

import '../../models/offer.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class CustomerOfferController {
  static Future<CustomerOffers> getCustomerOffers(int id, bool isActive) async {
    String path = '/posts/$id/with-offers';
    if (isActive) path = '/customers/me/posts/$id/order';
    final response = await DioClient.dio.get(path);

    return CustomerOffers.fromJson(response.data, isActive);
  }

  static Future<PostExtraDetails> getPostExtraDetails(
    int id,
    bool isAccepted,
  ) async {
    String path = '/posts/$id';
    if (isAccepted) path = '/vendors/me/posts/$id/order';
    final response = await DioClient.dio.get(path);

    return PostExtraDetails.fromJson(response.data, isAccepted);
  }

  static Future<ApiResponse<bool>> acceptCustomerOffer(int id) async {
    try {
      await DioClient.dio.post('/post-offers/$id/accept');
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> ignoreCustomerOffer(int id) async {
    try {
      await DioClient.dio.post('/post-offers/$id/ignore');
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
