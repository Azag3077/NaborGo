
import '../../models/notification.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class NotificationsController {
  static Future<PaginatedResponse<Notification>> getByUser({
    DateTime? after,
    int? pageNumber,
    int? pageSize
    }) async {
      try {
      final response = await DioClient.dio.get(
        notificationEndpoint,
        queryParameters: {
          'after': after,
          'PageNumber': pageNumber ?? 0,
          'PageSize': pageSize ?? 40,
        },
      );

      var paginatedResponse = PaginatedResponse.fromJson(response.data, Notification.fromJson);

      return paginatedResponse;
    } catch (e) {
      return Future.error(e);
    }
  }

  static Future<void> markAsRead(String notificationId) async {
    try {
      await DioClient.dio.patch(
        '$notificationEndpoint/$notificationId/read',
      );
    } catch (e) {
      return Future.error(e);
    }
  }
}