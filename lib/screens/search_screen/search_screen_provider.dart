import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/service.dart';
import '../../data/network/api_services/services.dart';
import '../../pages/vendor_list/page.dart';
import '../../routers/app_routes.dart';

class _AsyncNotifier extends AsyncNotifier<List<Service>> {
  int _totalCount = 0;
  int _pageNumber = 0;
  String _searchTerm = '';
  final _data = <Service>[];
  final _pageSize = 20;
  final _threshold = 200;
  bool _clearData = false;

  @override
  Future<List<Service>> build() async {
    final result = await ServicesController.getServices(
      searchTerm: _searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    if (_clearData) _data.clear();

    _clearData = false;

    _pageNumber++;
    _totalCount = result.totalCount;
    return _data..addAll(result.services);
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      ref.invalidate(searchServicesFutureNotifierProvider);
    }
    return true;
  }

  void onQuickRequest(BuildContext context, int id) {
    invalidate();
    // ref.read(customerHomeFutureProvider.notifier).invalidate();
    pushNamed(context, VendorListPage.routeName, arguments: id);
  }

  void onChanged(String value) {
    // _totalCount = 0;
    // _pageNumber = 0;
    _data.clear();
    _clearData = true;
    _searchTerm = value;
    // onRefresh();
    ref.invalidate(searchServicesFutureNotifierProvider);
  }

  Future<void> invalidate() async {
    _totalCount = 0;
    _pageNumber = 0;
    _searchTerm = '';
    _clearData = true;
    ref.invalidateSelf();
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    invalidate();
  }
}

final searchServicesFutureNotifierProvider =
    AsyncNotifierProvider<_AsyncNotifier, List<Service>>(_AsyncNotifier.new);
