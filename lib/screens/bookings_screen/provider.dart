import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../data/models/customer_orders.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/app_routes.dart';
import '../../utils/dail_contact.dart';
import 'components/cancel_booking_modal.dart';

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
      ref.invalidate(ordersFutureNotifierProvider(arg));
    }
    return true;
  }

  void retry() {
    _pageNumber = 0;
    state = const AsyncLoading();
    ref.invalidate(ordersFutureNotifierProvider(arg));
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

  void onCancel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: whiteText,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30.0.r),
        ),
      ),
      builder: (BuildContext context) {
        return const CancelBookingModalSheet();
      },
    );
  }
}

final openedCardsStateProvider =
    StateProviderFamily<Set<String>, String>((_, __) => {});

final ordersFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<CustomerOrder>, String>(
        _AsyncNotifier.new);
