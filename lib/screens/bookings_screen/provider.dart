import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/orders.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/app_routes.dart';

class _AsyncNotifier extends FamilyAsyncNotifier<List<OrderDetails>, String> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;

  @override
  Future<List<OrderDetails>> build(String arg) async {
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
      ref.invalidate(ordersFutureNotifierProvider);
    }
    return true;
  }

  void refresh() {
    state = const AsyncLoading();
    ref.invalidate(ordersFutureNotifierProvider);
  }

  Future<void> onVendorService(BuildContext context, String id) async {
    pushNamed(
      context,
      AppRoutes.vendorProfile.routeName,
      arguments: id,
    );
  }
}

final ordersFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<OrderDetails>, String>(
        _AsyncNotifier.new);
