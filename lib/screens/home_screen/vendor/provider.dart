import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/enums.dart';
import '../../../data/models/documents.dart';
import '../../../data/models/order_pending_action.dart';
import '../../../data/models/statistics.dart';
import '../../../data/network/api_services/documents.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/statistics.dart';
import '../../../pages/account/page.dart';
import '../../../pages/current_vendor_profile/page.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/kyc/page.dart';
import '../../../pages/order_details/regular/components/modals.dart';
import '../../../pages/order_details/regular/customer/provider.dart';
import '../../../pages/post_and_regular_order_details/page.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../navigation_bar_screen/provider.dart';
import '../ad_provider.dart';

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  Future<void> refreshState([bool refreshFeeds = true]) async {
    _ref.invalidate(vendorDocumentFutureProvider);
    _ref.invalidate(homeSwiperAdsProvider);
    await _ref.read(vendorStatisticsFutureProvider.notifier).refresh();

    if (refreshFeeds) {
      return await _ref.read(communityTabProvider.notifier).onRetry();
    }
  }

  void onProfile(BuildContext context) {
    final routeName = _ref.read(userProfileProvider)!.isGuest
        ? AccountScreen.routeName
        : CurrentVendorProfilePage.routeName;
    pushNamed(context, routeName);
  }

  void onViewOrder(BuildContext context, OrderPendingAction order) async {
    final userProfile = _ref.read(userProfileProvider);
    if (userProfile == null) {
      return;
    }

    final currentUserId = userProfile.id;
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
          postId: order.id,
          isRegularOrder: true,
          isOwnedByCurrentUser: isCurrentUserCustomer,
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
      );
    }

    _ref.invalidate(pendingActionsProvider);
  }

  Future<void> onCancelOrder(BuildContext context, String orderId) async {
    final notifier = ValueNotifier<bool>(false);

    await showDialog<bool?>(
      context: context,
      builder: (_) => CancelAlertModal(
          message: 'Are you sure?',
          pryActBtnText: 'Cancel',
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
  }

  void _updateLoadingButton(LoadableButton btn, bool append, String orderId) =>
      _ref
          .read(loadingStateProvider(orderId).notifier)
          .update((loadingButtons) {
        if (append) return {...loadingButtons, btn};

        loadingButtons.remove(btn);
        return {...loadingButtons};
      });

  Future<void> onDismissCompletedOrder(String orderId) async {
    final response = await OrdersController.markPendingActionSeen(orderId);

    if (response.hasError) {
      showSnackBar(response.error!.message, SnackBarType.error);
      return;
    }

    // Invalidate pending actions to fetch new data
    _ref.invalidate(pendingActionsProvider);
  }

  void onAccount(BuildContext context) =>
      pushNamed(context, AccountScreen.routeName);

  Future<void> onAnnouncement(BuildContext context, Document? doc) async {
    final result = await pushNamed(context, KycGetStartedPage.routeName, arguments: doc);
    
    // Refresh documents after returning from KYC
    if (result != null && context.mounted) {
      _ref.invalidate(vendorDocumentFutureProvider);
    }
  }

  void onBellIcon(BuildContext context) => _switchBottomNavTo(4);

  void onExplore() => _switchBottomNavTo(1);

  void onCompleted() => _switchBottomNavTo(3, 2);

  void onOngoing() => _switchBottomNavTo(3, 1);

  void onPending() => _switchBottomNavTo(3, 0);

  void onThisYear() => _switchBottomNavTo(2);

  void onThisMonth() => _switchBottomNavTo(2);

  void onThisWeek() => _switchBottomNavTo(2);

  void _switchBottomNavTo(int index, [int tabIndex = 0]) => _ref
      .read(navigationScreenProvider.notifier)
      .updatePageIndex(index, null, tabIndex);
}

final vendorHomePageProvider = Provider((ref) => _Provider(ref));

final vendorDocumentFutureProvider = FutureProvider<Document?>((ref) async {
  final userProfile = ref.watch(userProfileProvider);

  if (userProfile?.isDocumentVerified == true) return null;

  return await DocumentsService.getDocuments();
});

final vendorStatisticsFutureProvider =
    AsyncNotifierProvider<_VendorStatisticsNotifier, VendorStatistics>(
        _VendorStatisticsNotifier.new);

class _VendorStatisticsNotifier extends AsyncNotifier<VendorStatistics> {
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
  Future<VendorStatistics> build() async {
    try {
      final result = await VendorStatisticsService.getVendorStatistics();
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
      final result = await VendorStatisticsService.getVendorStatistics();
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
