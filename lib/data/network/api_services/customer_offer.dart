import 'package:dio/dio.dart';

import '../../enums.dart';
import '../../models/offer.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class CustomerOfferController {
  static Future<PostOrderOffers> getPostOffers(int id) async {
    final response = await DioClient.dio.get('/posts/$id/with-offers');

    return PostOrderOffers.fromJson(response.data);
  }

  static Future<VendorPostDetails> getCustomerPostDetails(int id) async {
    final path = '/customers/me/posts/$id/order';
    final response = await DioClient.dio.get(path);

    return VendorPostDetails.fromJson(response.data);
  }

  static Future<PostAddressAndFiles> getPostAddressAndFiles(int id) async {
    final response = await DioClient.dio.get('/posts/$id');

    return PostAddressAndFiles.fromJson(response.data);
  }

  static Future<CustomerPostDetails> getVendorPostDetails(int id) async {
    final response = await DioClient.dio.get('/helpers/me/posts/$id/order');

    return CustomerPostDetails.fromJson(response.data);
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

  /// Report a post offer for inappropriate content
  static Future<ApiResponse<bool>> reportOffer({
    required int offerId,
    required OfferReportType reportType,
    String? additionalDetails,
  }) async {
    try {
      await DioClient.dio.post(
        '/post-offers/$offerId/report',
        data: {
          'reportType': reportType.name,
          if (additionalDetails != null && additionalDetails.isNotEmpty)
            'details': additionalDetails,
        },
      );
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
