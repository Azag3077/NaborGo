import 'package:dio/dio.dart';

import '../../models/offer.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class CustomerOfferController {
  static Future<CustomerOffers> getCustomerOffers(int id) async {
    final response = await DioClient.dio.get('/posts/$id/with-offers');

    return CustomerOffers.fromJson(response.data);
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
