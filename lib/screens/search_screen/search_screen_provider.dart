import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../../services/models/service.dart';
import '../../utils/providers.dart';

final searchTermStateProvider = StateProvider((_) => '');

class _AsyncNotifier extends AsyncNotifier<List<Service>> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;

  final controller = TextEditingController();

  @override
  Future<List<Service>> build() async {
    final apiService = await ref.read(apiServiceProvider.future);
    final result = await apiService.services.getServices(
      searchTerm: ref.read(searchTermStateProvider),
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _pageNumber++;
    _totalCount = result.totalCount;
    return [...state.value ?? [], ...result.services];
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      ref.invalidate(searchScreenFutureNotifierProvider);
    }
    return true;
  }

  void refresh() {
    state = const AsyncLoading();
    ref.invalidate(searchScreenFutureNotifierProvider);
  }

  Future<void> onService(BuildContext context, String id) async {
    pushNamed(
      context,
      AppRoutes.vendorProfile.routeName,
      arguments: id,
    );
  }

  void onQuickRequest(BuildContext context, int id) {
    // ref.invalidate(searchScreenFutureNotifierProvider);
    // return;
    pushNamed(context, AppRoutes.vendorList.routeName, arguments: id);
  }
}

final searchScreenFutureNotifierProvider =
    AsyncNotifierProvider<_AsyncNotifier, List<Service>>(_AsyncNotifier.new);
