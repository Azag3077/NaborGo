import 'dart:async';

import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/models/notification.dart';
import '../../data/models/orders.dart';
import '../../data/network/api_response.dart';
import '../../data/network/api_services/notifications.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_screen_args.dart';
import '../../utils/paginated_provider.dart';
import '../../utils/providers.dart';
import '../post_and_regular_order_details/page.dart';

final notificationPageProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<Notification>, Null>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedNotifier<Notification, Null> {
  final _sizePerPage = 20;

  @override
  void onResume() => onRefresh();

  @override
  Future<PaginatedResponse<Notification>> fetchData(
      {required int pageNumber, required int pageSize, DateTime? after}) async {
    return await NotificationsController.getByUser(
      after: after,
      pageSize: _sizePerPage,
      pageNumber: pageNumber,
    );
  }

  void onTapNotification(BuildContext context, int index) async {
    final notification = state.value![index];

    if (!notification.isRead) {
      state.value![index] = notification.markAsRead();

      // Do not await this.
      NotificationsController.markAsRead(notification.id);

      // Invalidate to refresh hasUnread status
      ref.invalidate(hasUnreadNotificationsProvider);
    }

    state = AsyncData([...state.value!]);

    // If notification is not viewable, only mark as read but don't navigate
    if (!notification.isViewable) return;

    if (!context.mounted) return;

    if (notification.screenIdentifier != null &&
        notification.entityId != null) {
      if (notification.screenIdentifier == 'OrderDetails') {
        final orderDetails = RegularOrder(
          id: notification.entityId!,
          otherPartyName: '',
          otherPartyPhotoFileUri: null,
          serviceAction: '',
          priceLastProposedByCurrentUser: false,
          createdOn: DateTime.now(),
          statusDateChanged: DateTime.now(),
          status: RegularOrderStatus.$Created,
          postId: null,
          isCurrentUserCustomer: true,
          onHold: true,
        );
        pushNamed(
          context,
          OrderDetailsPageBuilder.routeName,
          arguments: OrderDetailsPageBuilderArgs(
            postId: orderDetails.id,
            isRegularOrder: true,
            isOwnedByCurrentUser: orderDetails.isCurrentUserCustomer,
            routedFrom: PostOrderDetailsRoutedFrom.notification,
          ),
        );
      }

      if (notification.screenIdentifier == 'OrderChat') {
        pushNamed(
          context,
          ChatScreen.routeName,
          arguments: ChatScreenArgs(
            username: '',
            isRegularOrder: false,
            orderId: notification.entityId!,
            photoFileUri: '',
          ),
        );
      }

      if (notification.screenIdentifier == 'PostDetails') {
        pushNamed(
          context,
          OrderDetailsPageBuilder.routeName,
          arguments: OrderDetailsPageBuilderArgs(
            postId: int.parse(notification.entityId!),
            isRegularOrder: true,
            // UNKNOWN AT THIS POINT
            isOwnedByCurrentUser: true,
            // UNKNOWN AT THIS POINT
            isSharedPost: true,
            routedFrom: PostOrderDetailsRoutedFrom.notification,
          ),
        );
      }
    }
  }

  void markAsReadById(String notificationId) {
    final currentList = state.value;
    if (currentList == null) return;

    final index = currentList.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;

    final updatedList = [...currentList];
    updatedList[index] = currentList[index].markAsRead();
    state = AsyncData(updatedList);
  }

  Future<void> markAllAsRead() async {
    final currentList = state.value;
    if (currentList == null || currentList.isEmpty) return;

    // Mark all as read in the UI immediately
    final updatedList = currentList.map((n) => n.markAsRead()).toList();
    state = AsyncData(updatedList);

    // Call the API
    try {
      await NotificationsController.markAllAsRead();
      // Invalidate to refresh hasUnread status
      ref.invalidate(hasUnreadNotificationsProvider);
      // Refresh the notifications list
      await onRefresh(true);
    } catch (e) {
      // Revert on error
      state = AsyncData(currentList);
      rethrow;
    }
  }
}
