import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/notification.dart';
import '../../data/network/api_response.dart';
import '../../data/network/api_services/notifications.dart';
import '../../routers/router.dart';
import '../../utils/paginated_provider.dart';
import '../task_order_details/regular/customer/page.dart';

final notificationPageProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<Notification>, Null>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedNotifier<Notification, Null> {
  final _sizePerPage = 20;

  @override
  void onResume() => onRefresh();

  @override
  Future<PaginatedResponse<Notification>> fetchData({
    required int pageNumber,
    required int pageSize,
    DateTime? after
  }) async {
    return await NotificationsController.getByUser(
      after: after,
      pageSize: _sizePerPage,
      pageNumber: pageNumber,
    );
  }

  void onTapNotification1(BuildContext context, int index) {
    final notification = state.value!.elementAt(index);
    state.value![index] = notification.markAsRead();
    state = AsyncData(state.value!);

    // Navigate
    if (notification.screenIdentifier != null){
      if (notification.screenIdentifier == 'OrderDetails'){
        pushNamed(context, notification.screenIdentifier!, arguments: CustomerRegularOrderDetailsPage(null, notification.screenIdentifier));
      }
    }
  }

  void onTapNotification(BuildContext context, int index) async {
    final notification = state.value![index];

    state.value![index] = notification.markAsRead();
    state = AsyncData([...state.value!]);

    await NotificationsController.markAsRead(notification.id);

    if (!context.mounted) return;

    if (notification.screenIdentifier != null) {
      if (notification.screenIdentifier == 'OrderDetails') {
        pushNamed(
          context,
          notification.screenIdentifier!,
          arguments: CustomerRegularOrderDetailsPage(null, notification.entityId),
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
}