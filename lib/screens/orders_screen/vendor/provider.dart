import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/spinner.dart';
import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/vendor_orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/paginated_provider.dart';
import '../../../utils/toast.dart';

class _AsyncNotifier extends PaginatedNotifier<VendorOrder, String> {
  @override
  Future<PaginatedResponse<VendorOrder>> fetchData() async {
    return await OrdersController.getVendorOrders(
      status: arg,
      pageSize: pageSize,
      pageNumber: pageNumber,
    );
  }

  bool appointmentCardIsExpanded(String value) =>
      ref.read(openedCardsStateProvider(arg)).contains(value);

  void onExpandVendorOrderCard(String value) {
    ref.read(openedCardsStateProvider(arg).notifier).update((values) {
      if (values.contains(value)) {
        values.removeWhere((i) => i == value);
        return {...values};
      }
      return {...values, value};
    });
  }

  void onContact(BuildContext context, VendorOrder order) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call ${order.customerFullName}',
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

  void onChat(BuildContext context, VendorOrder order) =>
      pushNamed(context, AppRoutes.chat.routeName, arguments: order);

  Future<void> onAccept(BuildContext context, String orderId) async {
    showSpinnerDialog(context, canPop: false);

    final response = await OrdersController.acceptOrder(orderId);

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);

    if (response.hasData) {
      showToast('Order successfully accepted');

      /// Remove the accepted order from the list instead of refreshing.
      final item = state.value!.singleWhere((order) => order.id == orderId);
      removeItem(item);

      /// Refresh On-Going tab state.
      final id = OrderStatus.pending.serverName;
      ref.invalidate(vendorOrdersFutureNotifierProvider(id));
    }
  }

  Future<void> onCancel(BuildContext context, String orderId) async {
    final controller = TextEditingController();

    Future<void> handleCancelOrder() async {
      pop(context);
      showSpinnerDialog(context, canPop: false);
      final response = await OrdersController.rejectOrder(
        id: orderId,
        comment: controller.text.trim(),
      );

      if (!context.mounted) return;
      pop(context);

      if (response.hasError) return showToast(response.error!.message);

      if (response.hasData) {
        showToast('Order successfully canceled');

        /// Remove the accepted order from the list instead of refreshing.
        final item = state.value!.singleWhere((order) => order.id == orderId);
        removeItem(item);
      }
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Cancel Order',
          pryButtonText: 'No',
          secButtonText: 'Cancel order',
          titleContentSpace: 32.0.h,
          contentActionSpace: 24.0.h,
          onPryButton: () => pop(context),
          onSecButton: handleCancelOrder,
          secBtnBgColor: salmonRedColor,
          constraints: const BoxConstraints(),
          content: CustomTextField(
            controller: controller,
            hintText: 'Enter reason (Optional)',
            radius: 12.0.r,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.sp,
              vertical: 14.0.sp,
            ),
          ),
        );
      },
    );

    // Dispose the controller.
    Future.delayed(const Duration(milliseconds: 300), controller.dispose);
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

final vendorOrdersFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<VendorOrder>, String>(
        _AsyncNotifier.new);
