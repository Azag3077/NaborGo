import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/spinner.dart';
import '../../../components/webview.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../pages/booking_summary/page.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/paginated_provider.dart';
import '../../../utils/toast.dart';
import '../../navigation_bar_screen/provider.dart';

class _AsyncNotifier extends PaginatedNotifier<CustomerOrder, String> {
  @override
  Future<PaginatedResponse<CustomerOrder>> fetchData({
    required int pageNumber,
    required int pageSize,
  }) async {
    return await OrdersController.getCustomerOrders(
      status: arg,
      pageSize: pageSize,
      pageNumber: pageNumber,
    );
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
        removeItem((order) => order.id == orderId);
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
    return;
    pushNamed(context, AppRoutes.completeOrder.routeName, arguments: orderId);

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
        removeItem((order) => order.id == orderId);
        // removeItem(item);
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

  Future<void> onPressed(
    BuildContext context,
    String orderId,
    OrderStatus status,
  ) async {
    if (status != OrderStatus.completed) {
      return pushNamed(context, BookingSummaryPage.routeName).ignore();
    }

    showSpinnerDialog(context, canPop: false);
    final result = await OrdersController.generatePaymentLink(orderId);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      return showToast(result.error!.message);
    }

    final _ = await Navigator.push(context, MaterialPageRoute(builder: (_) {
      return WebView(
        url: result.data!,
        onExit: (status) => showToast(status),
      );
    }));

    print(_);
  }

  void onRequestVendor(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(0);
}

final openedCardsStateProvider =
    StateProviderFamily<Set<String>, String>((_, __) => {});

final customerOrdersFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<CustomerOrder>, String>(
        _AsyncNotifier.new);
