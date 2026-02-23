import 'package:dio/dio.dart';

import '../../models/review.dart';
import '../../models/service.dart';
import '../../models/service_price_item_template.dart';
import '../../models/vendor_profile.dart';
import '../../models/vendor_service.dart';
import '../../models/vendor_service_full_details.dart';
import '../../utils.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class ServicesController {
  static Future<ServicesData> getServices({
    String? searchTerm,
    int? pageNumber,
    required int pageSize,
  }) async {
    final response = await DioClient.dio.get(
      servicesEndpoint,
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );
    return ServicesData.fromJson(response.data);
  }

  static Future<PaginatedResponse<Service>> getAllServices({
    String? searchTerm,
    int? pageNumber,
    required int pageSize,
  }) async {
    final response = await DioClient.dio.get(
      servicesEndpoint,
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );
    return PaginatedResponse.fromJson(response.data, Service.fromJson);
  }

  static Future<PaginatedResponse<VendorService>> getVendorServices({
    required int serviceId,
    double? latitude,
    double? longitude,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      vendorServicesEndpoint,
      queryParameters: {
        'ServiceId': serviceId,
        'Latitude': latitude,
        'Longitude': longitude,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, VendorService.fromJson);
  }

  static Future<VendorProfile> getVendorProfile(String vendorServiceId) async {
    final path = '$vendorServicesEndpoint/$vendorServiceId';
    final response = await DioClient.dio.get(path);

    return VendorProfile.fromJson(response.data);
  }

  static Future<VendorServiceFullDetails> getVendorServiceFullDetails(
      String vendorServiceId) async {
    final path = '$vendorServicesEndpoint/$vendorServiceId/full-details';
    final response = await DioClient.dio.get(path);

    return VendorServiceFullDetails.fromJson(response.data);
  }

  static Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final response = await DioClient.dio.get('/users/$userId');
    return response.data;
  }

  static Future<VendorUser> getVendorUser() async {
    final response = await DioClient.dio.get('/vendors/me');

    return VendorUser.fromJson(response.data);
  }

  static Future<ApiResponse<bool>> updateAvailability(
    String id,
    bool isActive,
  ) async {
    final path = '$vendorServicesEndpoint/$id/availability';
    final data = {'isActive': isActive};
    try {
      await DioClient.dio.put(path, data: data);
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> updateDescription(
    String id,
    String description,
  ) async {
    final path = '$vendorServicesEndpoint/$id/description';
    final data = {'description': description};
    try {
      await DioClient.dio.put(path, data: data);
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> updateMedia(
    String id, {
    required List<String> currentFileUris,
    required List<String> newFiles,
  }) async {
    final path = '$vendorServicesEndpoint/$id/media';
    final formData = FormData();

    for (final uri in currentFileUris) {
      formData.fields.add(MapEntry('Args.CurrentFileUris', uri));
    }

    for (final filePath in newFiles) {
      final file = await multipartFile(filePath);
      formData.files.add(MapEntry('Args.NewFiles', file));
    }

    try {
      await DioClient.dio.put(path, data: formData);
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<PaginatedResponse<Review>> getVendorReviews({
    required String id,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      vendorReviewsEndpoint,
      queryParameters: {
        'VendorServiceId': id,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, Review.fromJson);
  }

  static Future<PaginatedResponse<Review>> getHelperReviews({
    required String id,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/helper/reviews',
      queryParameters: {
        'UserId': id,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, Review.fromJson);
  }

  static Future<ApiResponse<bool>> reviewVendor({
    required String id,
    required String comment,
    required int rating,
    required bool isRegularOrder,
  }) async {
    try {
      await DioClient.dio.post(
        isRegularOrder
            ? '/vendor-orders/$id/reviews'
            : '/post-orders/$id/reviews',
        data: {'rating': rating, 'comment': comment},
      );
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<List<ServicePriceItemTemplate>> getServicePriceItemTemplates(
      int serviceId) async {
    try {
      final response =
          await DioClient.dio.get('/service-price-item-templates/$serviceId');
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => ServicePriceItemTemplate.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<VendorPricing?> getVendorServicePricing(
      String vendorServiceId) async {
    try {
      final response =
          await DioClient.dio.get('/vendor-service-pricings/$vendorServiceId');
      return VendorPricing.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  static Future<ApiResponse<bool>> updateVendorServicePricing({
    required String vendorServiceId,
    required String pricingType,
    double? startingPrice,
    String? notes,
    List<Map<String, dynamic>>? priceItems,
    bool? requireMaterialCost,
  }) async {
    try {
      await DioClient.dio.put(
        '/vendor-service-pricings',
        data: {
          'vendorServiceId': vendorServiceId,
          'pricingType': pricingType,
          if (startingPrice != null) 'startingPrice': startingPrice,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
          if (priceItems != null) 'priceItems': priceItems,
          if (requireMaterialCost != null)
            'requireMaterialCost': requireMaterialCost,
        },
      );
      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
