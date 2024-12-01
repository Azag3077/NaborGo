import 'package:dio/dio.dart';

import '../constants.dart';
import '../models/service.dart';
import '../models/vendor_profile.dart';
import '../models/vendor_service.dart';

class ServicesController {
  ServicesController(this._dio);

  final Dio _dio;

  Future<ServicesModel> getServices({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await _dio.get(
      servicesEndpoint,
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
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
}
