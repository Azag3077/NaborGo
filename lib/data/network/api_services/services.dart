import '../../../models/review.dart';
import '../../../services/constants.dart';
import '../../../services/models/service.dart';
import '../../../services/models/vendor_profile.dart';
import '../../../services/models/vendor_service.dart';
import '../dio_client.dart';

class ServicesController {
  final _dio = DioClient().dio;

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
