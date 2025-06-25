import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../pages/task_order_details/post/customer/page.dart';
import '../../../pages/task_order_details/post/customer_new/page.dart';
import '../../../pages/task_order_details/post/vendor/page.dart';
import '../../../pages/task_order_details/regular/customer/page.dart';
import '../../../pages/task_order_details/state.dart';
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
    if (details.postId == null) {
      pushNamed(
        context,
        CustomerRegularOrderDetailsPage.routeName,
        arguments: details,
      );
    } else {
      pushNamed(
      context,
      PostOrderDetailsPageBuilder.routeName,
      arguments: PostOrderDetailsPageBuilderArgs(
        postId: details.postId ?? details.id,
        isRegularOrder: details.postId == null,
        isOwnedByCustomer: details.isCustomer,
        routedFrom: OrderDetailsRoutedFrom.myOrders,
        orderTab: arg,
      ),
    );
    }

    return;

    ///
    // else if (details.isCustomer) {
    //   pushNamed(
    //     context,
    //     CustomerPostOrderDetailsPage.routeName,
    //     arguments: PostOrderDetailsPageArgsOld(
    //       postId: details.postId!,
    //       routeFrom: PostOrderDetailsRouteFrom.order,
    //       tab: arg,
    //     ),
    //   );
    // } else {
    //   pushNamed(
    //     context,
    //     VendorPostOrderDetailsPage.routeName,
    //     arguments: PostOrderDetailsPageBuilderArgs(
    //       postId: details.postId!,
    //       isRegularOrder: true,
    //       isOwnedByCustomer: details.isCustomer,
    //       routedFrom: OrderDetailsRoutedFrom.myOrders,
    //       orderTab: arg,
    //     ),
    //     // arguments: VendorPostOrderDetailsPageArgs(
    //     //   postId: details.postId!,
    //     //   routeFrom: VendorPostOrderDetailsRouteFrom.order,
    //     //   tab: arg,
    //     // ),
    //   );
    // }
  }

  void onRequestVendor(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(0);
}
