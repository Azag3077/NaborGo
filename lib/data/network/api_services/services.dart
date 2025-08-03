import 'package:dio/dio.dart';

import '../../models/review.dart';
import '../../models/service.dart';
import '../../models/vendor_profile.dart';
import '../../models/vendor_service.dart';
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

  static Future<List<VendorUserService>> getVendorUserServices() async {
    const path = '$vendorServicesEndpoint/me';
    final response = await DioClient.dio.get(path);

    return (response.data as List)
        .map((json) => VendorUserService.fromJson(json))
        .toList();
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
}
