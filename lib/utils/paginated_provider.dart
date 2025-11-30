import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/network/api_response.dart';

final didPullToRefreshProvider =
    StateProvider.family<bool, String>((_, __) => false);

abstract class PaginatedNotifier<T, Arg>
    extends FamilyAsyncNotifier<List<T>, Arg> {
  final int _pageSize = 20;
  final double _threshold = 200.0;
  int _pageNumber = 0;
  int _totalCount = 0;
  bool _didRefresh = false;
  bool _isFetching = false;

  Future<PaginatedResponse<T>> fetchData({
    required int pageNumber,
    required int pageSize,
  });

  void onResume() => {};

  void onRefresh1() {}

  @override
  Future<List<T>> build(Arg arg) async {
    ref.onResume(onResume);
    
    // Check if we already have data - if so, return it and refresh in background
    final cachedData = state.valueOrNull;
    if (cachedData != null && cachedData.isNotEmpty) {
      // Refresh in background without blocking
      Future.microtask(() => onRefresh());
      return cachedData;
    }
    
    return await _fetchData();
  }

  Future<List<T>> _fetchData() async {
    _isFetching = true;
    
    // Store current data before attempting fetch
    final cachedData = state.valueOrNull;
    
    try {
      final result = await fetchData(
        pageNumber: _pageNumber,
        pageSize: _pageSize,
      );

      _isFetching = false;

      _totalCount = result.totalCount;

      final prevData = state.valueOrNull ?? [];

      if (_didRefresh) prevData.clear();
      _didRefresh = false;

      state = AsyncData([...prevData, ...result.data]);
      return state.value!;
    } catch (e) {
      _isFetching = false;
      
      // If we have cached data, preserve it and set state to data
      // Otherwise, rethrow to show error screen
      if (cachedData != null && cachedData.isNotEmpty) {
        state = AsyncData(cachedData);
        return cachedData;
      } else {
        rethrow;
      }
    }
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final length = state.value!.length;
    final pixels = scrollNotification.metrics.pixels;
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;

    if (pixels >= limit && length < _totalCount && !_isFetching) {
      _pageNumber++;
      ref.invalidateSelf();
      // _fetchData();
    }
    return true;
  }

  Future<void> onPullToRefresh(String ptrId) async {
    ref.read(didPullToRefreshProvider(ptrId).notifier).state = true;
    await onRefresh();
    ref.read(didPullToRefreshProvider(ptrId).notifier).state = false;
  }

  Future<void> onRefresh([bool showLoading = false]) async {
    _pageNumber = 0;
    if (showLoading) {
      state = const AsyncLoading();
    } else {
      _didRefresh = true;
    }
    ref.invalidateSelf();
    // await _fetchData();
  }

  void removeItem(bool Function(T) callback) {
    final item = state.value!.singleWhere(callback);

    final data = state.value!;
    data.remove(item);
    state = AsyncData(data);
    _totalCount--;
  }
}
