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
    debugPrint('DEBUG: PaginatedNotifier.build called with arg=$arg');
    ref.onResume(onResume);
    
    debugPrint('DEBUG: Fetching data');
    return await _fetchData();
  }

  Future<List<T>> _fetchData() async {
    // Prevent concurrent fetches
    if (_isFetching) {
      debugPrint('DEBUG: Already fetching, returning current state');
      return state.valueOrNull ?? [];
    }
    
    _isFetching = true;
    
    // Store current data before attempting fetch
    final cachedData = state.valueOrNull;
    
    // Capture refresh flag at start of fetch to avoid race conditions
    final isRefresh = _didRefresh;
    if (isRefresh) {
      _didRefresh = false;
    }
    
    try {
      final result = await fetchData(
        pageNumber: _pageNumber,
        pageSize: _pageSize,
      );

      _isFetching = false;

      _totalCount = result.totalCount;

      // Create new list to avoid mutations
      final List<T> newData;
      if (isRefresh) {
        // Fresh start - use only new data
        newData = List.from(result.data);
      } else {
        // Pagination - append to existing data
        final prevData = cachedData ?? [];
        newData = [...prevData, ...result.data];
      }

      state = AsyncData(newData);
      return newData;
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
    debugPrint('DEBUG: PaginatedNotifier.onRefresh called with showLoading=$showLoading');
    _pageNumber = 0;
    _didRefresh = true;
    
    if (showLoading) {
      debugPrint('DEBUG: Setting state to AsyncLoading');
      state = const AsyncLoading();
    }
    
    debugPrint('DEBUG: Calling ref.invalidateSelf()');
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
