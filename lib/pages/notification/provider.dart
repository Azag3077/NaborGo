import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/notification.dart';
import '../../data/network/api_response.dart';
import '../../utils/paginated_provider.dart';

final notificationPageProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<Notification>, Null>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedNotifier<Notification, Null> {
  @override
  void onResume() => onRefresh();

  @override
  Future<PaginatedResponse<Notification>> fetchData({
    required int pageNumber,
    required int pageSize,
  }) async {
    const datLen = 63;
    final lstLen = min(pageSize, datLen - (pageNumber * pageSize));
    final data = List.generate(lstLen, (index) {
      return Notification(
        title: 'Order Accepted ${index + 1 + pageNumber * pageSize}',
        subtitle: 'Your order was accepted',
      );
    });

    await Future.delayed(const Duration(seconds: 2));
    return PaginatedResponse<Notification>(totalCount: datLen, data: data);
  }

  void onTapNotification(BuildContext context, int index) {
    final notification = state.value!.elementAt(index);
    state.value![index] = notification.markAsRead();
    state = AsyncData(state.value!);
  }
}
