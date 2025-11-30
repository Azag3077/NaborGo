import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/network/api_response.dart';
import '../utils/snack_bar.dart';
import 'base.dart';

int initPage = 0;

abstract class PaginatedAsyncNotifier<T>
    extends BaseAsyncNotifier<PaginatedResponse<T>> {
  int _page = initPage;
  bool _isFetching = false;
  String _search = '';
  CancelToken _cancelToken = CancelToken();
  Timer? _debounce;
  Object? _lastError;
  StackTrace? _lastStackTrace;
  Timer? _errorDismissTimer;

  Future<PaginatedResponse<T>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  });

  void _onCancel() {
    if (_search.isNotEmpty) {
      Future.microtask(onRefresh);
      _search = '';
    }

    if (state.valueOrNull?.data.isEmpty ?? true) {
      invalidate();
    }
  }

  void _onDispose() {
    _cancelToken.cancel();
    _debounce?.cancel();
  }

  @override
  FutureOr<PaginatedResponse<T>> buildState() async {
    ref.onCancel(_onCancel);
    ref.onDispose(_onDispose);

    // Check if we already have data - if so, return it and refresh in background
    final cachedData = state.valueOrNull;
    if (cachedData != null) {
      // Refresh in background without blocking
      Future.microtask(() => onRefresh());
      clearError();
      return cachedData;
    }

    final result = await _build();
    clearError();
    return result;
  }

  Future<PaginatedResponse<T>> _build() async =>
      await fetchData(page: _page, search: _search, cancelToken: _cancelToken);

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      /// Cancel previous request if it's ongoing
      _cancelToken.cancel();
      _cancelToken = CancelToken();
      _search = query;
      _isFetching = false;
      onRefresh();
    });
  }

  Future<void> onRetry() async {
    // Don't clear state if we have cached data
    if (!state.hasValue) {
      state = const AsyncLoading();
    }
    await _fetchData(rebuild: true);
  }

  Future<bool?> onRefresh() async => await _fetchData(rebuild: true);

  Future<bool?> onFetch() async => await _fetchData(rebuild: false);

  /// Gets the last error that occurred during refresh
  Object? get lastError => _lastError;
  
  /// Gets the last stack trace that occurred during refresh
  StackTrace? get lastStackTrace => _lastStackTrace;
  
  /// Clears the last error
  void clearError() {
    _lastError = null;
    _lastStackTrace = null;
    _errorDismissTimer?.cancel();
    _errorDismissTimer = null;
  }
  
  /// Sets error and auto-dismisses after 3 seconds, then auto-retries
  void _setErrorWithAutoDismiss(Object error, StackTrace stackTrace) {
    _lastError = error;
    _lastStackTrace = stackTrace;
    
    // Auto-dismiss error after 3 seconds
    _errorDismissTimer?.cancel();
    _errorDismissTimer = Timer(const Duration(seconds: 3), () {
      _lastError = null;
      _lastStackTrace = null;
      
      // Auto-retry after dismissing error (connection might be restored)
      if (state.hasValue) {
        onRefresh();
      }
    });
  }

  Future<bool?> _fetchData({required bool rebuild}) async {
    if (_isFetching) return null;

    _page++;

    if (rebuild) {
      _page = initPage;
    } else if (state.value!.data.length >= state.value!.totalCount) {
      return null;
    }
    _isFetching = true;

    // Store current data before attempting fetch
    final cachedData = state.valueOrNull;
    
    try {
      final result = await _build();

      if (rebuild) {
        state = AsyncData(result);
        // Clear error on successful refresh
        _lastError = null;
        _lastStackTrace = null;
      } else {
        final prevData = state.value!.data;
        final data = [...prevData, ...result.data];
        final value = result.copyWith(data: data);

        state = AsyncData(value);
      }

      return true;
    } catch (e, st) {
      if (e is DioException && CancelToken.isCancel(e)) {
        if (!rebuild) _page = initPage;
      } else {
        _page = initPage;
        // Preserve existing data when error occurs during refresh/retry
        if (cachedData == null) {
          state = AsyncValue.error(e, st);
        } else {
          // Keep old data and store error separately with auto-dismiss
          _setErrorWithAutoDismiss(e, st);
          // Ensure state stays as data
          state = AsyncData(cachedData);
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!rebuild && cachedData == null) {
            showSnackBar(
              'There was an error fetching more data. '
              'Pls refresh or try again later.',
              SnackBarType.error,
            );
          }
        });
      }
      return false;
    } finally {
      _isFetching = false;
    }
  }
}

abstract class PaginatedFamilyAsyncNotifier<T, Arg>
    extends FamilyAsyncNotifier<PaginatedResponse<T>, Arg> {
  int _page = initPage;
  bool _isFetching = false;
  String _search = '';
  CancelToken _cancelToken = CancelToken();
  Timer? _debounce;
  Object? _lastError;
  StackTrace? _lastStackTrace;
  Timer? _errorDismissTimer;

  Future<PaginatedResponse<T>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  });

  void onResume() {
    if (state.valueOrNull?.data.isEmpty ?? true) {
      Future.microtask(() => onRetry());
    }
  }

  void onCancel() {
    if (_search.isNotEmpty) {
      Future.microtask(() => onRetry());
      _search = '';
    }
  }

  @override
  Future<PaginatedResponse<T>> build(Arg arg) async {
    ref.onResume(onResume);
    ref.onCancel(onCancel);

    // Check if we already have data - if so, return it and refresh in background
    final cachedData = state.valueOrNull;
    if (cachedData != null) {
      // Refresh in background without blocking
      Future.microtask(() => onRefresh());
      return cachedData;
    }

    return _build(arg);
  }

  Future<PaginatedResponse<T>> _build(Arg arg) async {
    final result = await fetchData(
      page: _page,
      search: _search,
      cancelToken: _cancelToken,
    );

    final previousData = _page == initPage ? [] : state.value!.data;

    return result.copyWith(data: [...previousData, ...result.data]);
  }

  Future<void> onRetry() async {
    // Don't clear state if we have cached data
    if (!state.hasValue) {
      state = const AsyncLoading();
    }
    await _fetchData(rebuild: true);
  }

  Future<void> onRefresh() async => await _fetchData(rebuild: true);

  Future<void> onFetch() async => await _fetchData(rebuild: false);

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      /// Cancel previous request if it's ongoing
      _cancelToken.cancel();
      _cancelToken = CancelToken();
      _search = query;
      _isFetching = false;
      onRefresh();
    });
  }

  /// Gets the last error that occurred during refresh
  Object? get lastError => _lastError;
  
  /// Gets the last stack trace that occurred during refresh
  StackTrace? get lastStackTrace => _lastStackTrace;
  
  /// Clears the last error
  void clearError() {
    _lastError = null;
    _lastStackTrace = null;
    _errorDismissTimer?.cancel();
    _errorDismissTimer = null;
  }
  
  /// Sets error and auto-dismisses after 3 seconds, then auto-retries
  void _setErrorWithAutoDismiss(Object error, StackTrace stackTrace) {
    _lastError = error;
    _lastStackTrace = stackTrace;
    
    // Auto-dismiss error after 3 seconds
    _errorDismissTimer?.cancel();
    _errorDismissTimer = Timer(const Duration(seconds: 3), () {
      _lastError = null;
      _lastStackTrace = null;
      
      // Auto-retry after dismissing error (connection might be restored)
      if (state.hasValue) {
        onRefresh();
      }
    });
  }

  Future<void> _fetchData({required bool rebuild}) async {
    if (_isFetching) return;

    _page++;
    _isFetching = true;

    if (rebuild) {
      _page = initPage;
    } else if (state.value!.data.length >= state.value!.totalCount) {
      return;
    }

    // Store current data before attempting fetch
    final cachedData = state.valueOrNull;

    try {
      final value = await _build(arg);
      state = AsyncValue.data(value);
      // Clear error on successful refresh
      _lastError = null;
      _lastStackTrace = null;
    } catch (e, st) {
      if (e is DioException && CancelToken.isCancel(e)) {
        if (!rebuild) _page = initPage;
      } else {
        _page = initPage;
        // Preserve existing data when error occurs during refresh/retry
        if (cachedData == null) {
          state = AsyncValue.error(e, st);
        } else {
          // Keep old data and store error separately with auto-dismiss
          _setErrorWithAutoDismiss(e, st);
          // Ensure state stays as data
          state = AsyncData(cachedData);
        }
      }
    } finally {
      _isFetching = false;
    }
  }
}
