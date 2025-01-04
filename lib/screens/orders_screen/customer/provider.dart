import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/spinner.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/paginated_provider.dart';
import '../../../utils/toast.dart';

class _AsyncNotifier extends PaginatedNotifier<CustomerOrder, String> {
  @override
  Future<PaginatedResponse<CustomerOrder>> fetchData() async {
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
        final item = state.value!.singleWhere((order) => order.id == orderId);
        removeItem(item);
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
    pushNamed(context, AppRoutes.completeOrder.routeName, arguments: orderId);
    return;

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
        final item = state.value!.singleWhere((order) => order.id == orderId);
        removeItem(item);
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
