import '../../models/review.dart';
import '../../models/service.dart';
import '../../models/vendor_profile.dart';
import '../../models/vendor_service.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class ServicesController {
  static Future<ServicesData> getServices({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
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

  static Future<VendorServices> getVendorServices({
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

    return VendorServices.fromJson(response.data);
  }

  static Future<VendorProfile> getVendorProfile(String serviceId) async {
    final response =
        await DioClient.dio.get('$vendorServicesEndpoint/$serviceId');

    return VendorProfile.fromJson(response.data);
  }

  static Future<VendorProfile> orderVendor(String id) async {
    print(DioClient.tokens?.access);
    final response = await DioClient.dio.post(
      orderEndpoint,
      data: {'VendorServiceId': id},
    );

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
