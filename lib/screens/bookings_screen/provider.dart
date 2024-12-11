import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../components/spinner.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../data/models/customer_orders.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/app_routes.dart';
import '../../utils/dail_contact.dart';
import '../../utils/toast.dart';

class _AsyncNotifier extends FamilyAsyncNotifier<List<CustomerOrder>, String> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;

  @override
  Future<List<CustomerOrder>> build(String arg) async {
    final result = await OrdersController.getCustomerOrders(
      status: arg,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _pageNumber++;
    _totalCount = result.totalCount;
    return [...state.value ?? [], ...result.orders];
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      // ref.invalidate(ordersFutureNotifierProvider(aa));
      ref.invalidateSelf();
    }
    return true;
  }

  void retry() {
    _pageNumber = 0;
    state = const AsyncLoading();
    // ref.invalidate(ordersFutureNotifierProvider(arg));
    ref.invalidateSelf();
  }

  bool appointmentCardIsExpanded(String value) =>
      ref.read(openedCardsStateProvider(arg)).contains(value);

  void onExpandCustomerOrderCard(String value) {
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

  void onChat(BuildContext context, String userId) =>
      pushNamed(context, AppRoutes.chat.routeName, arguments: userId);

  void onAccept(BuildContext context) {}

  void onCancel(BuildContext context, String orderId) {
    Future<void> handleCancelBooking() async {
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
          title: 'Cancel Booking',
          pryButtonText: 'No',
          secButtonText: 'Cancel booking',
          onPryButton: () => pop(context),
          onSecButton: handleCancelBooking,
          secBtnBgColor: salmonRedColor,
        );
      },
    );
  }

  void onPressed(BuildContext context) {}
}

final openedCardsStateProvider =
    StateProviderFamily<Set<String>, String>((_, __) => {});

final ordersFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<CustomerOrder>, String>(
        _AsyncNotifier.new);
