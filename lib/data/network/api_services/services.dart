import '../../../models/review.dart';
import '../../../models/vendor_profile.dart';
import '../../../models/vendor_service.dart';
import '../../../services/constants.dart';
import '../../../services/models/service.dart';
import '../dio_client.dart';

abstract class ServicesController {
  static final _dio = DioClient().dio;

  static Future<Services> getServices({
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

    return Services.fromJson(response.data);
  }

  static Future<VendorServices> getVendorServices({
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

    return VendorServices.fromJson(response.data);
  }

  static Future<VendorProfile> getVendorProfile(String serviceId) async {
    final response = await _dio.get('$vendorServicesEndpoint/$serviceId');

    return VendorProfile.fromJson(response.data);
  }

  static Future<VendorProfile> orderVendor(String id) async {
    final response = await _dio.post(
      orderEndpoint,
      queryParameters: {'VendorServiceId': id},
    );

    return VendorProfile.fromJson(response.data);
  }

  static Future<Reviews> getVendorReviews({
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
