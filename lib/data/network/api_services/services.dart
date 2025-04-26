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

  static Future<Reviews> getVendorReviews({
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

    return Reviews.fromJson(response.data);
  }
}
