import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/models/order_pending_action.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../data/network/constants.dart';
import '../../../pages/account/page.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/notification/page.dart';
import '../../../pages/order_details/regular/components/modals.dart';
import '../../../pages/order_details/regular/customer/provider.dart';
import '../../../pages/post_and_regular_order_details/page.dart';
import '../../../pages/vendors/page.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../navigation_bar_screen/provider.dart';
import '../../search_screen/search_screen_provider.dart';
import '../ad_provider.dart';
import '../pending_action_seen_storage.dart';
import 'notifier.dart';

class _Provider {
  _Provider(this.ref) {
    ref.read(chatHubProvider.notifier);
  }

  final Ref ref;

  Future<void> onQuickRequest(BuildContext context, Service service) async =>
      pushNamed(context, VendorsPage.routeName, arguments: service);

  Future<void> onSearchService() async {
    _switchBottomNavTo(1);
    await Future.delayed(const Duration(milliseconds: 700));
    ref.read(searchServicesFutureNotifierProvider.notifier).focusSearchField();
  }

  void onMoreQuickRequest() => _switchBottomNavTo(1);

  Future<void> refreshState([bool showLoadingState = false]) async {
    ref.invalidate(customerPendingActionsProvider);
    ref.invalidate(homeServicesFutureProvider);
    ref.invalidate(homeSwiperAdsProvider);

    if (showLoadingState) {
      return await ref.read(communityTabProvider.notifier).onRetry();
    } else {
      await ref.read(communityTabProvider.notifier).onRefresh();
      return;
    }
  }

  void _switchBottomNavTo(int index) =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(index);

  void onExplore() => _switchBottomNavTo(3);

  Future<void> onCancelOrder(BuildContext context, String orderId) async {
    final notifier = ValueNotifier<bool>(false);

    await showDialog<bool?>(
      context: context,
      builder: (_) => CancelAlertModal(
          message:
              "If you cancel, you'll be able to request help from another vendor right away.",
          pryActBtnText: 'Cancel & Find New Vendor',
          notifier: notifier,
          callback: _cancelOrder,
          id: orderId),
    );

    notifier.dispose();
  }

  Future<void> _cancelOrder(BuildContext context, [String? orderId]) async {
    if (orderId == null) return;
    _updateLoadingButton(LoadableButton.serviceNotStarted, true, orderId);
    final response = await OrdersController.cancelOrderPrice(orderId);
    _updateLoadingButton(LoadableButton.cancel, false, orderId);

    if (!context.mounted) return;

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    showSnackBar(
      'Order canceled successfully!',
      SnackBarType.success,
    );
    pushNamed(context, VendorsPage.routeName,
        arguments: response.data!.service);
  }

  void _updateLoadingButton(LoadableButton btn, bool append, String orderId) =>
      ref.read(loadingStateProvider(orderId).notifier).update((loadingButtons) {
        if (append) return {...loadingButtons, btn};

        loadingButtons.remove(btn);
        return {...loadingButtons};
      });

  void onViewOrder(BuildContext context, OrderPendingAction order) async {
    final currentUserId = ref.read(userProfileProvider)!.id;
    final isCurrentUserCustomer = order.customerUserId == currentUserId;
    if (order.postId != null) {
      pushNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          // partialDetails: orderDetails.toJson(),
          postId: order.postId,
          isRegularOrder: false,
          isOwnedByCurrentUser: isCurrentUserCustomer,
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
      );
    } else {
      pushNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          // partialDetails: orderDetails.toJson(),
          postId: order.id,
          isRegularOrder: true,
          isOwnedByCurrentUser: isCurrentUserCustomer,
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
      );
    }

    await PendingActionSeenStorage.markSeen(order.id, order.status);
    ref.invalidate(customerPendingActionsProvider);
  }

  Future<void> onRetry() async {
    ref.read(communityTabProvider.notifier).onRetry();
    ref.invalidate(homeServicesFutureProvider);
  }

  Future<void> refresh() async {
    return ref.refresh(homeServicesFutureProvider);
  }

  void onBellIcon(BuildContext context) =>
      pushNamed(context, NotificationPage.routeName);

  void onProfile(BuildContext context) =>
      pushNamed(context, AccountScreen.routeName);

  void onPostFeed(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).showPostBottomSheet(context);
}

final customerHomePageProvider = Provider((ref) => _Provider(ref));

final homeServicesFutureProvider = FutureProvider<ServicesData>(
    (_) async => await ServicesController.getServices(pageSize: 9));

final customerPendingActionsProvider =
    FutureProvider.autoDispose<OrderPendingAction?>((_) async {
  final sw = Stopwatch()..start();
  final result = await OrdersController.getPendingAction();

  final delay = const Duration(milliseconds: 1500) - sw.elapsed;
  if (!delay.isNegative) await Future.delayed(delay);

  return result;
});

final chatHubProvider = StateNotifierProvider<ChatHubNotifier, void>((ref) {
  return ChatHubNotifier(ref, '$baseUrl$orderStatusNotifierHub');
});
