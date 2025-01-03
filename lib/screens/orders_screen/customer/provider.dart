import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/spinner.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/providers.dart';
import '../../../utils/toast.dart';

class _AsyncNotifier extends FamilyAsyncNotifier<List<CustomerOrder>, String> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;
  bool _isRefreshing = false;

  @override
  Future<List<CustomerOrder>> build(String arg) async {
    final result = await OrdersController.getCustomerOrders(
      status: arg,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _pageNumber++;
    _totalCount = result.totalCount;

    final prevData = state.value ?? [];

    if (_isRefreshing) prevData.clear();
    _isRefreshing = false;

    return [...prevData, ...result.orders];
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      // ref.invalidate(customerOrdersFutureNotifierProvider(aa));
      ref.invalidateSelf();
    }
    return true;
  }

  Future<void> onPullToRefresh(String ptrProviderId) async {
    ref.read(isPullToRefreshProvider(ptrProviderId).notifier).state = true;
    await onRefresh();
    ref.read(isPullToRefreshProvider(ptrProviderId).notifier).state = false;
  }

  Future<void> onRefresh([bool showLoading = false]) async {
    _pageNumber = 0;
    if (showLoading) {
      state = const AsyncLoading();
    } else {
      _isRefreshing = true;
    }
    return await ref.refresh(customerOrdersFutureNotifierProvider(arg).future);
  }

  bool appointmentCardIsExpanded(String value) =>
      ref.read(openedCardsStateProvider(arg)).contains(value);

  void onExpandOrderCard(String value) {
    ref.read(openedCardsStateProvider(arg).notifier).update((values) {
      if (values.contains(value)) {
        values.removeWhere((i) => i == value);
        return {...values};
      }
      return {...values, value};
    });
  }

  void onContact(BuildContext context, CustomerOrder order) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call ${order.vendorName}',
          pryButtonText: Work4MeText.inAppCall,
          secButtonText: Work4MeText.dialNumber,
          onPryButton: () {},
          onSecButton: () {
            pop(context);
            // TODO: 'order.phoneNumber' does not exist yet.
            dialContact('0123456789');
          },
        );
      },
    );
  }

  void onChat(BuildContext context, CustomerOrder order) =>
      pushNamed(context, AppRoutes.chat.routeName, arguments: order);

  void onCancel(BuildContext context, String orderId) {
    Future<void> handleCancelOrder() async {
      pop(context);
      showSpinnerDialog(context, canPop: false);
      final response = await OrdersController.cancelOrder(orderId);

      if (!context.mounted) return;
      pop(context);

      if (response.hasError) return showToast(response.error!.message);

      if (response.hasData) {
        showToast('Order successfully canceled');

        /// Remove the deleted order from the list instead of refreshing.
        state.value!.removeWhere((order) => order.id == orderId);
        state = AsyncData([...state.value!]);
        _totalCount--;
      }
    }

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Cancel Order',
          pryButtonText: 'No',
          secButtonText: 'Cancel order',
          onPryButton: () => pop(context),
          onSecButton: handleCancelOrder,
          secBtnBgColor: salmonRedColor,
        );
      },
    );
  }

  void onComplete(BuildContext context, String orderId) {
    Future<void> handleCancelOrder() async {
      pop(context);
      showSpinnerDialog(context, canPop: false);
      final response = await OrdersController.cancelOrder(orderId);

      if (!context.mounted) return;
      pop(context);

      if (response.hasError) return showToast(response.error!.message);

      if (response.hasData) {
        showToast('Order successfully canceled');

        /// Remove the deleted order from the list instead of refreshing.
        state.value!.removeWhere((order) => order.id == orderId);
        state = AsyncData([...state.value!]);
        _totalCount--;
      }
    }

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Cancel Order',
          pryButtonText: 'No',
          secButtonText: 'Cancel order',
          onPryButton: () => pop(context),
          onSecButton: handleCancelOrder,
          secBtnBgColor: salmonRedColor,
        );
      },
    );
  }

  void onPressed(BuildContext context) {}
}

final openedCardsStateProvider =
    StateProviderFamily<Set<String>, String>((_, __) => {});

final customerOrdersFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<CustomerOrder>, String>(
        _AsyncNotifier.new);
