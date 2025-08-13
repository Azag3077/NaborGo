import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/enums.dart';
import '../../../data/models/orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../post_and_regular_order_details/page.dart';
import '../../../providers/pagination.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/navigation_bar_screen/provider.dart';
import '../../../screens/navigation_bar_screen/unattended_order_count_notifier.dart';

final customerOrdersPageProvider = AsyncNotifierProviderFamily<_Notifier,
    PaginatedResponse<RegularOrder>, OrderTab>(_Notifier.new);


class _Notifier extends PaginatedFamilyAsyncNotifier<RegularOrder, OrderTab> {
  final _sizePerPage = 20;

  OrderSortMode get _sortMode => ref.watch(customerOrderSortModeProvider);

  @override
  Future<PaginatedResponse<RegularOrder>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    // read current sort mode
    final int sortParam = _sortMode == OrderSortMode.defaultOrder ? 1 : 2;

    return await OrdersController.getCustomerOrders(
      status: arg.isAll ? null : arg.label,
      pageSize: _sizePerPage,
      pageNumber: page,
      // NEW: forward sort mode
      sortMode: sortParam,
    );
  }


  void updateSingle(RegularOrder orderDetails) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == orderDetails.id).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = orderDetails;

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void addSingle(RegularOrder orderDetails) {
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

  RegularOrder? _getItem(String orderId) {
    if (!state.hasValue) return null;
    return state.value!.data.where((e) => e.id == orderId).firstOrNull;
  }

  void updateStatus(String orderId, RegularOrderStatus status) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == orderId).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = item.copyWith(status: status);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void updateDispute(String orderId, Dispute dispute) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == orderId).firstOrNull;

    if (item == null) return;

    // data[data.indexOf(item)] = item.copyWith(
    //     extraDetails: item.extraDetails?.copyWith(dispute: dispute));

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

  void updateStatusDateChanged(String orderId, DateTime statusDateChanged) {
    final item = _getItem(orderId);
    if (item == null) return;

    final data = state.value!.data;
    data[data.indexOf(item)] =
        item.copyWith(statusDateChanged: statusDateChanged);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void updateOnHold(String orderId, bool onHold) {
    final item = _getItem(orderId);
    if (item == null) return;

    final data = state.value!.data;
    data[data.indexOf(item)] = item.copyWith(onHold: onHold);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, RegularOrder details) async {
    ref.read(unattendedOrderCountProvider.notifier).markAsSeen(details.id);
    pushNamed(
      context,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: details.postId ?? details.id,
        isRegularOrder: details.postId == null,
        isOwnedByCurrentUser: details.isCurrentUserCustomer,
        routedFrom: PostOrderDetailsRoutedFrom.myOrders,
        orderTab: arg,
      ),
    );
  }

  void onRequestVendor(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(0);
}

final StateProvider<OrderSortMode> customerOrderSortModeProvider =
    StateProvider<OrderSortMode>((final Ref ref) => OrderSortMode.defaultOrder);