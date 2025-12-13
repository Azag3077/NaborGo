import '../../models/notification.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class NotificationsController {
  static Future<PaginatedResponse<Notification>> getByUser(
      {DateTime? after, int? pageNumber, int? pageSize}) async {
    try {
      final response = await DioClient.dio.get(
        notificationEndpoint,
        queryParameters: {
          'after': after,
          'PageNumber': pageNumber ?? 0,
          'PageSize': pageSize ?? 40,
        },
      );

      var paginatedResponse =
          PaginatedResponse.fromJson(response.data, Notification.fromJson);

      return paginatedResponse;
    } catch (e) {
      return Future.error(e);
    }
  }

  static Future<void> markAsRead(String notificationId) async {
    try {
      await DioClient.dio.put(
        '$notificationEndpoint/$notificationId/read',
      );
    } catch (e) {
      return Future.error(e);
    }
  }

  static Future<bool> hasUnreadNotifications() async {
    try {
      final response = await DioClient.dio.get(
        '$notificationEndpoint/me/has-unread',
      );
      return response.data['hasUnread'] as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> markAllAsRead() async {
    try {
      await DioClient.dio.put(
        '$notificationEndpoint/me/read-all',
      );
    } catch (e) {
      return Future.error(e);
    }
  }

  static Future<int> getUnreadCount({int? screenIdentifier}) async {
    try {
      final response = await DioClient.dio.get(
        '$notificationEndpoint/me/unread-count',
        queryParameters: screenIdentifier != null
            ? {'screenIdentifier': screenIdentifier}
            : null,
      );
      return response.data['count'] as int? ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Mark notifications as read by entityId and screenIdentifier
  /// e.g., mark all OrderDetails notifications for a specific order as read
  static Future<void> markAsReadByEntity({
    required String entityId,
    required int screenIdentifier,
  }) async {
    try {
      await DioClient.dio.put(
        '$notificationEndpoint/$entityId/read-by-entity',
        queryParameters: {
          'screenIdentifier': screenIdentifier,
        },
      );
    } catch (e) {
      return Future.error(e);
    }
  }
}
