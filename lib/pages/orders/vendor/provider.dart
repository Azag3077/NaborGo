import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/models/vendor_orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../pages/order_details/page.dart';
import '../../../providers/pagination.dart';
import '../../../routers/router.dart';
import '../../../screens/navigation_bar_screen/unattended_order_count_notifier.dart';

final vendorOrdersFutureNotifierProvider = AsyncNotifierProviderFamily<
    _Notifier, PaginatedResponse<VendorOrder>, OrderTab?>(_Notifier.new);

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

  void updateSingle(VendorOrder orderDetails) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == orderDetails.id).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = orderDetails;

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void addSingle(VendorOrder orderDetails) {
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

  VendorOrder? _getItem(String orderId) {
    if (!state.hasValue) return null;
    return state.value!.data.where((e) => e.id == orderId).firstOrNull;
  }

  void updateStatus(String orderId, RegularOrderStatus status) {
    final item = _getItem(orderId);
    if (item == null) return;

    final data = state.value!.data;
    data[data.indexOf(item)] = item.copyWith(status: status);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void updatePrice(String orderId, num price) {
    final item = _getItem(orderId);
    if (item == null) return;

    final data = state.value!.data;
    data[data.indexOf(item)] = item.copyWith(price: price);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void updateDispute(String orderId, Dispute dispute) {
    final item = _getItem(orderId);
    if (item == null) return;

    final data = state.value!.data;
    data[data.indexOf(item)] = item.copyWith(
        extraDetails: item.extraDetails?.copyWith(dispute: dispute));

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void updateStatusDateChanged(String orderId, DateTime statusDateChanged) {
    final item = _getItem(orderId);
    if (item == null) return;

    final data = state.value!.data;
    data[data.indexOf(item)] =
        item.copyWith(statusDateChanged: statusDateChanged);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  // void updatePriceAgreed(String orderId, bool value) {
  //   final item = _getItem(orderId);
  //   if (item == null) return;
  //
  //   final data = state.value!.data;
  //   data[data.indexOf(item)] =
  //       item.copyWith(priceAgreed: value);
  //
  //   final value = state.value!.copyWith(data: data);
  //   state = AsyncData(value);
  // }

  void onPressed(BuildContext context, VendorOrder details) async {
    ref.read(unattendedOrderCountProvider.notifier).markAsSeen(details.id);

    pushNamed(
      context,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: details.id,
        isRegularOrder: details.postId == null,
        isOwnedByCurrentUser: false,
        routedFrom: PostOrderDetailsRoutedFrom.myOrders,
        orderTab: arg,
      ),
    );
  }
}
