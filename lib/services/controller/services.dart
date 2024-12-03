import 'package:dio/dio.dart';

import '../../models/review.dart';
import '../constants.dart';
import '../models/service.dart';
import '../models/vendor_profile.dart';
import '../models/vendor_service.dart';
import 'auth.dart';

class ServicesController {
  ServicesController(this._dio, this._auth);

  final Dio _dio;
  final AuthController _auth;

  Future<ServicesModel> getServices({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final accessToken = await _auth.getAccessToken();
    final response = await _dio.get(
      servicesEndpoint,
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
      options: Options(headers: {
        'Authorization': 'Bearer $accessToken',
      }),
    );

    return ServicesModel.fromJson(response.data);
  }

  Future<VendorServiceResponse> getVendorServices({
    required int serviceId,
    double? latitude,
    double? longitude,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await _dio.get(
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

    return VendorServiceResponse.fromJson(response.data);
  }

  Future<VendorProfile> getVendorProfile(String serviceId) async {
    final response = await _dio.get('$vendorServicesEndpoint/$serviceId');

    return VendorProfile.fromJson(response.data);
  }

  Future<VendorProfile> orderVendor(String id) async {
    final response = await _dio.post(
      orderEndpoint,
      queryParameters: {'VendorServiceId': id},
    );

    return VendorProfile.fromJson(response.data);
  }

  Future<Reviews> getVendorReviews({
    required String id,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await _dio.get(
      vendorReviewsEndpoint,
      queryParameters: {
        'VendorServiceId': id,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return Reviews.fromJson(response.data);
  }
}
