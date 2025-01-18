import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/network/api_response.dart';

final didPullToRefreshProvider =
    StateProvider.family<bool, String>((_, __) => false);

abstract class PaginatedNotifier<T, Arg>
    extends FamilyAsyncNotifier<List<T>, Arg> {
  int pageSize = 20;
  int pageNumber = 0;
  int _totalCount = 0;
  double threshold = 200.0;
  bool _didRefresh = false;
  bool _isFetching = false;

  Future<PaginatedResponse<T>> fetchData();

  void onResume() => {};

  @override
  Future<List<T>> build(Arg arg) async {
    ref.onResume(onResume);
    return await _fetchData();
  }

  Future<List<T>> _fetchData() async {
    _isFetching = true;
    final result = await fetchData();
    _isFetching = false;

    _totalCount = result.totalCount;

    final prevData = state.value ?? [];

    if (_didRefresh) prevData.clear();
    _didRefresh = false;

    state = AsyncData([...prevData, ...result.data]);
    return state.value!;
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final length = state.value!.length;
    final pixels = scrollNotification.metrics.pixels;
    final limit = scrollNotification.metrics.maxScrollExtent - threshold;

    if (pixels >= limit && length < _totalCount && !_isFetching) {
      pageNumber++;
      _fetchData();
    }
    return true;
  }

  Future<void> onPullToRefresh(String ptrId) async {
    ref.read(didPullToRefreshProvider(ptrId).notifier).state = true;
    await onRefresh();
    ref.read(didPullToRefreshProvider(ptrId).notifier).state = false;
  }

  Future<void> onRefresh([bool showLoading = false]) async {
    pageNumber = 0;
    if (showLoading) {
      state = const AsyncLoading();
    } else {
      _didRefresh = true;
    }
    await _fetchData();
  }

  void removeItem(bool Function(T) callback) {
    final item = state.value!.singleWhere(callback);

    final data = state.value!;
    data.remove(item);
    state = AsyncData(data);
    _totalCount--;
  }
}
