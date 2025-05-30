import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../pages/task_order_details/post/customer_order/page.dart';
import '../../../pages/task_order_details/post/vendor_from_regular/page.dart';
import '../../../pages/task_order_details/regular/customer/page.dart';
import '../../../pages/task_order_details/regular/customer/pre_page.dart';
import '../../../pages/task_order_details/regular/customer/provider.dart';
import '../../../providers/pagination.dart';
import '../../../routers/app_routes.dart';
import '../../navigation_bar_screen/provider.dart';

final customerOrdersPageProvider = AsyncNotifierProviderFamily<_Notifier,
    PaginatedResponse<OrderDetails>, OrderTab?>(_Notifier.new);

class _Notifier extends PaginatedFamilyAsyncNotifier<OrderDetails, OrderTab?> {
  final _sizePerPage = 20;

  @override
  Future<PaginatedResponse<OrderDetails>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await OrdersController.getCustomerOrders(
      status: arg?.label,
      pageSize: _sizePerPage,
      pageNumber: page,
    );
  }

  void updateSingle(OrderDetails orderDetails) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == orderDetails.id).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = orderDetails;

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void addSingle(OrderDetails orderDetails) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final newData = [orderDetails, ...data];
    final value = state.value!.copyWith(data: newData);
    state = AsyncData(value);
  }

  void removeSingle(String orderId) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    data.removeWhere((e) => e.id == orderId);
    final value = state.value!.copyWith(data: [...data]);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, OrderDetails details) async {
    ref.read(orderDetailsStateProvider.notifier).state = details;

    if (details.postId == null) {
      pushNamed(
        context,
        // CustomerRegularOrderDetailsPage.routeName,
        CustomerRegularOrderDetailsPrePage.routeName,
        arguments: details,
      );
    } else if (details.isCustomer) {
      pushNamed(
        context,
        CustomerPostOrderDetailsFromRegularPage.routeName,
        arguments: (details.postId, arg),
      );
    } else {
      pushNamed(
        context,
        VendorPostOrderDetailsFromRegularPage.routeName,
        arguments: (details.postId, arg),
      );
    }
  }

  void onRequestVendor(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(0);
}
