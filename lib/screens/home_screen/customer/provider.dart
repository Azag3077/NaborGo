import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/models/order_pending_action.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../data/network/constants.dart';
import '../../../pages/account/customer/page.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/notification/page.dart';
import '../../../pages/order_details/page.dart';
import '../../../pages/vendors/page.dart';
import '../../../utils/providers.dart';
import '../../../utils/toast.dart';
import '../../chat/chat_hub.dart';
import '../../navigation_bar_screen/provider.dart';
import '../../navigation_bar_screen/unattended_order_count_notifier.dart';
import '../../search_screen/search_screen_provider.dart';
import '../pending_action_seen_storage.dart';

class _Provider {
  _Provider(this.ref) {
    _setupSignalRListener();
  }

  final Ref ref;

  void _setupSignalRListener() {
    final chatHub = ref.read(chatHubProvider);

    chatHub.connect();

    chatHub.onOrderStatusChanged((data) {
      ref.invalidate(customerPendingActionsProvider);
    });

    chatHub.onUnattendedOrderCountIncremented(() {
      ref.read(unattendedOrderCountProvider.notifier).increment();
    });

    chatHub.setOnReconnected(() {
      ref.invalidate(customerPendingActionsProvider);
    });

    chatHub.setOnDisconnected(
        (error) => showToast('Connection lost. Reconnecting...'));
  }

  Future<void> onQuickRequest(BuildContext context, Service service) async {
    pushNamed(context, VendorsPage.routeName, arguments: service);
    Future.delayed(const Duration(seconds: 1), () {
      ref.invalidate(customerHomeFutureProvider);
      ref.read(searchServicesFutureNotifierProvider.notifier).fetchInitial();
    });
  }

  Future<void> onSearchService() async {
    ref.read(navigationScreenProvider.notifier).updatePageIndex(1);
    await Future.delayed(const Duration(milliseconds: 700));
    ref.read(searchServicesFutureNotifierProvider.notifier).focusSearchField();
  }

  void onMoreQuickRequest() =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(1);

  void onCommunity() =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(3);

  void onViewOrder(BuildContext context, OrderPendingAction order) async {
    final currentUserId = ref.read(userProfileProvider)!.id;
    final orderDetails = order.toOrderDetails(currentUserId);
    if (order.postId != null) {
      pushNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          object: orderDetails,
          postId: orderDetails.postId,
          isRegularOrder: false,
          isOwnedByCurrentUser: orderDetails.isCurrentUserCustomer,
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
      );
    } else {
      pushNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          object: orderDetails,
          postId: orderDetails.id,
          isRegularOrder: true,
          isOwnedByCurrentUser: orderDetails.isCurrentUserCustomer,
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
      );
    }

    await PendingActionSeenStorage.markSeen(order.id, order.status);
    ref.invalidate(customerPendingActionsProvider);
  }

  Future<void> onRetry() async {
    ref.read(communityTabProvider.notifier).onRetry();
    ref.invalidate(customerHomeFutureProvider);
  }

  Future<void> refresh() async {
    return ref.refresh(customerHomeFutureProvider);
  }

  void onBellIcon(BuildContext context) =>
      pushNamed(context, NotificationPage.routeName);

  void onProfile(BuildContext context) =>
      pushNamed(context, CustomerAccountScreen.routeName);

  void onPostFeed(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).showPostBottomSheet(context);
}

final customerHomeFutureProvider1 = Provider((ref) => _Provider(ref));

final customerHomeFutureProvider = FutureProvider<ServicesData>(
    (ref) async => await ServicesController.getServices(pageSize: 20));

final customerPendingActionsProvider =
    FutureProvider.autoDispose<OrderPendingAction?>((ref) async {
  final response = await OrdersController.getPendingAction();
  if (response.hasError) {
    return null;
  }

  final action = response.data;
  if (action == null) {
    return null;
  }

  final seen = await PendingActionSeenStorage.hasSeen(action.id, action.status);
  if (seen) {
    return null;
  }

  return action;
});

final chatHubProvider = Provider<ChatHub>((ref) {
  return ChatHub('$baseUrl$orderStatusNotifierHub');
});
