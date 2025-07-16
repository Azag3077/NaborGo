import 'package:dio/dio.dart';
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
import '../../../providers/pagination.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/toast.dart';
import '../../chat/chat_screen.dart';

final vendorOrdersFutureNotifierProvider =
    AsyncNotifierProviderFamily<_Notifier, PaginatedResponse<VendorOrder>, OrderTab?>(
        _Notifier.new);

class _Notifier extends PaginatedFamilyAsyncNotifier<VendorOrder, OrderTab?> {
  final _sizePerPage = 20;

  @override
  Future<PaginatedResponse<VendorOrder>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await OrdersController.getVendorOrders(
      status: arg?.label,
      pageSize: _sizePerPage,
      pageNumber: page,
    );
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
      pushNamed(context, ChatScreen.routeName, arguments: order);

  // Future<void> onAccept(BuildContext context, String orderId) async {
  //   showSpinnerDialog(context, canPop: false);
  //
  //   final response = await OrdersController.acceptOrder(orderId);
  //
  //   if (!context.mounted) return;
  //   pop(context);
  //
  //   if (response.hasError) return showToast(response.error!.message);
  //
  //   if (response.hasData) {
  //     showToast('Order successfully accepted');
  //
  //     /// Remove the accepted order from the list instead of refreshing.
  //     removeItem((order) => order.id == orderId);
  //
  //     /// Refresh On-Going tab state.
  //     final id = OrderStatus.pending.serverName;
  //     ref.invalidate(vendorOrdersFutureNotifierProvider(id));
  //   }
  // }

  Future<void> onCancel1(BuildContext context, String orderId) async {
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
        // removeItem((order) => order.id == orderId);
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
          content: CustomTextFormField(
            controller: controller,
            hintText: 'Enter reason (Optional)',
            radius: 12.0.r,
          ),
        );
      },
    );

    // Dispose the controller.
    Future.delayed(const Duration(milliseconds: 300), controller.dispose);
  }

  void onComplete(BuildContext context, String orderId) {
    // pushNamed(context, AppRoutes.completeOrder.routeName, arguments: orderId);
    return;
  }

  void onPressed(BuildContext context) {}
}
