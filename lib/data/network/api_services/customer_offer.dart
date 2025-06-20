import 'package:dio/dio.dart';

import '../../models/offer.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class CustomerOfferController {
  static Future<PostOrderOffers> getPostOffers(int id) async {
    final response = await DioClient.dio.get('/posts/$id/with-offers');

    return PostOrderOffers.fromJson(response.data);
  }

  static Future<PostOrderExtraDetails> getPostExtraDetails(int id) async {
    final path = '/customers/me/posts/$id/order';
    final response = await DioClient.dio.get(path);

    return PostOrderExtraDetails.fromJson(response.data);
  }

  static Future<PostOrderMinimalDetails> getPostMinimalDetails(int id) async {
    final path = '/customers/me/posts/$id/order/minimal';
    final response = await DioClient.dio.get(path);

    return PostOrderMinimalDetails.fromJson(response.data);
  }

  static Future<CustomerOffers> getCustomerOffers(
    int id,
    bool useAddressEndpoint,
    bool useMinimal,
  ) async {
    late final String path;
    if (useAddressEndpoint) {
      path = '/posts/$id/with-offers';
    } else {
      path = '/customers/me/posts/$id/order/${useMinimal ? 'minimal' : ''}';
    }
    final response = await DioClient.dio.get(path);

    return CustomerOffers.fromJson(
        response.data, useAddressEndpoint, useMinimal);
  }

  static Future<CustomerOffers> getCustomerOffers1(
    int id,
    bool useAddressEndpoint,
    bool useMinimal,
  ) async {
    late final String path;
    if (useAddressEndpoint) {
      path = '/posts/$id/with-offers';
    } else {
      path = '/customers/me/posts/$id/order/${useMinimal ? 'minimal' : ''}';
    }
    final response = await DioClient.dio.get(path);

    return CustomerOffers.fromJson(
        response.data, useAddressEndpoint, useMinimal);
  }

  static Future<PostExtraDetailsOld> getPostExtraDetailsOld(
    int id,
    bool useAddressEndpoint,
  ) async {
    late final String path;
    if (useAddressEndpoint) {
      path = '/posts/$id';
    } else {
      path = '/vendors/me/posts/$id/order';
    }
    final response = await DioClient.dio.get(path);

    return PostExtraDetailsOld.fromJson(response.data, useAddressEndpoint);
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
