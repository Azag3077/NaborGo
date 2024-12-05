import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/service.dart';
import '../../data/network/api_services/services.dart';
import '../../routers/app_routes.dart';

class _AsyncNotifier extends AutoDisposeAsyncNotifier<List<Service>> {
  int _totalCount = 0;
  int _pageNumber = 0;
  String _searchTerm = '';
  final _data = <Service>[];
  final _pageSize = 20;
  final _threshold = 200;

  @override
  Future<List<Service>> build() async {
    final result = await ServicesController.getServices(
      searchTerm: _searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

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

  Future<void> onService(BuildContext context, String id) async {
    pushNamed(
      context,
      AppRoutes.vendorProfile.routeName,
      arguments: id,
    );
  }

  void onQuickRequest(BuildContext context, int id) {
    final List<Service> services = state.value!;
    final service = services.singleWhere((s) => s.id == id);
    services.remove(service);
    final newServices = <Service>[
      service,
      ...services,
    ];
    state = AsyncData(newServices);
    pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);
  }

  Future<void> onRefresh() async {
    ref.read(skipLoadingStateProvider.notifier).state = true;
    final _ = await ref.refresh(searchServicesFutureNotifierProvider.future);
    ref.read(skipLoadingStateProvider.notifier).state = false;
  }

  void onChanged(String value) {
    _totalCount = 0;
    _pageNumber = 0;
    _data.clear();
    _searchTerm = value;
    // onRefresh();
    ref.invalidate(searchServicesFutureNotifierProvider);
  }
}

final skipLoadingStateProvider = StateProvider<bool>((_) => false);

final searchServicesFutureNotifierProvider =
    AutoDisposeAsyncNotifierProvider<_AsyncNotifier, List<Service>>(
        _AsyncNotifier.new);
