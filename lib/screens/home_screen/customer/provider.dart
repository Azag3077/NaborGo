import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/enums.dart';
import '../../../data/models/order_pending_action.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../data/network/constants.dart';
import '../../../pages/account/page.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/order_details/regular/components/modals.dart';
import '../../../pages/order_details/regular/customer/provider.dart';
import '../../../pages/post_and_regular_order_details/page.dart';
import '../../../pages/vendors/page.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../navigation_bar_screen/provider.dart';
import '../../search_screen/search_screen.dart';
import '../../search_screen/search_screen_provider.dart';
import '../ad_provider.dart';
import '../pending_action_seen_storage.dart';
import 'notifier.dart';

class _Provider {
  _Provider(this.ref) {
    // Initialize ChatHub asynchronously to avoid blocking provider creation
    Future.microtask(() {
      try {
        ref.read(chatHubProvider.notifier);
      } catch (e) {
        debugPrint('ChatHub initialization error in _Provider: $e');
      }
    });
  }

  final Ref ref;

  Future<void> onQuickRequest(BuildContext context, Service service) async =>
      pushNamed(context, VendorsPage.routeName, arguments: service);

  Future<void> onSearchService(BuildContext context) async {
    pushNamed(context, SearchScreen.routeName);
    await Future.delayed(const Duration(milliseconds: 700));
    ref.read(searchServicesFutureNotifierProvider.notifier).focusSearchField();
  }

  void onMoreQuickRequest(BuildContext context) =>
      pushNamed(context, SearchScreen.routeName);

  Future<void> refreshState([bool showLoadingState = false]) async {
    ref.invalidate(pendingActionsProvider);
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

  void onExplore() => _switchBottomNavTo(1);

  Future<void> onCancelOrder(BuildContext context, String orderId) async {
    final notifier = ValueNotifier<bool>(false);

    await showDialog<bool?>(
      context: context,
      builder: (_) => CancelAlertModal(
          message:
              "If you cancel, you'll be able to request help from another vendor right away.",
          pryActBtnText: 'Cancel & Find New',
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
    
    // Close the modal
    pop(context);
    
    // Invalidate pending actions to remove the banner
    ref.invalidate(pendingActionsProvider);
    
    // Navigate to vendors page with the service
    pushNamed(context, VendorsPage.routeName,
        arguments: response.data!.service);
  }

  void _updateLoadingButton(LoadableButton btn, bool append, String orderId) =>
      ref.read(loadingStateProvider(orderId).notifier).update((loadingButtons) {
        if (append) return {...loadingButtons, btn};

        loadingButtons.remove(btn);
        return {...loadingButtons};
      });

  Future<void> onDismissCompletedOrder(String orderId) async {
    print('🔴 Dismissing completed order: $orderId');
    // Mark the completed order as seen so it won't show up anymore
    await PendingActionSeenStorage.markSeen(orderId, RegularOrderStatus.$Completed);
    print('🔴 Marked order as seen in storage');
    // Invalidate pending actions to refresh the banner list
    ref.invalidate(pendingActionsProvider);
    print('🔴 Invalidated pendingActionsProvider');
  }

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
    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onRetry() async {
    ref.read(communityTabProvider.notifier).onRetry();
    await ref.read(homeServicesFutureProvider.notifier).refresh();
  }

  Future<void> refresh() async {
    return ref.read(homeServicesFutureProvider.notifier).refresh();
  }

  void onBellIcon(BuildContext context) => _switchBottomNavTo(4);

  void onProfile(BuildContext context) =>
      pushNamed(context, AccountScreen.routeName);

  void onPostFeed(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).showPostBottomSheet(context);
}

final customerHomePageProvider = Provider((ref) => _Provider(ref));

final homeServicesFutureProvider = 
    AsyncNotifierProvider<_HomeServicesNotifier, ServicesData>(
        _HomeServicesNotifier.new);

class _HomeServicesNotifier extends AsyncNotifier<ServicesData> {
  Object? _lastError;
  StackTrace? _lastStackTrace;
  Timer? _errorDismissTimer;

  Object? get lastError => _lastError;
  StackTrace? get lastStackTrace => _lastStackTrace;

  void clearError() {
    _lastError = null;
    _lastStackTrace = null;
    _errorDismissTimer?.cancel();
    _errorDismissTimer = null;
  }
  
  void _setErrorWithAutoDismiss(Object error, StackTrace stackTrace) {
    _lastError = error;
    _lastStackTrace = stackTrace;
    
    // Auto-dismiss error after 3 seconds
    _errorDismissTimer?.cancel();
    _errorDismissTimer = Timer(const Duration(seconds: 3), () {
      _lastError = null;
      _lastStackTrace = null;
      
      // Auto-retry after dismissing error (connection might be restored)
      if (state.hasValue) {
        refresh();
      }
    });
  }

  @override
  Future<ServicesData> build() async {
    try {
      final result = await ServicesController.getServices(pageSize: 9);
      clearError();
      return result;
    } catch (e, st) {
      // Store error and rethrow on first load
      _setErrorWithAutoDismiss(e, st);
      rethrow;
    }
  }

  Future<void> refresh() async {
    final cachedData = state.valueOrNull;
    
    try {
      // Don't show loading state if we have cached data
      if (cachedData == null) {
        state = const AsyncLoading();
      }
      final result = await ServicesController.getServices(pageSize: 9);
      state = AsyncData(result);
      clearError();
    } catch (e, st) {
      if (cachedData == null) {
        state = AsyncValue.error(e, st);
      } else {
        _setErrorWithAutoDismiss(e, st);
        state = AsyncData(cachedData);
      }
    }
  }
}

final chatHubProvider = StateNotifierProvider<ChatHubNotifier, void>((ref) {
  // Keep this provider alive throughout the app lifecycle
  ref.keepAlive();
  final effectiveBaseUrl = getEffectiveBaseUrl();
  return ChatHubNotifier(ref, '$effectiveBaseUrl$orderStatusNotifierHub');
});
