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
  bool _isDisposed = false;
  bool _shouldResetOnResume = false;

  Future<PaginatedResponse<T>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  });

  void onResume() {
    if (_shouldResetOnResume) {
      _shouldResetOnResume = false;
      _resetState();
    } else if (state.valueOrNull?.data.isEmpty ?? true) {
      Future.microtask(() => onRetry());
    }
  }

  void onCancel() {
    if (_search.isNotEmpty) {
      Future.microtask(() => onRefresh());
      _search = '';
    }
  }

  @override
  FutureOr<PaginatedResponse<T>> buildState() async {
    final link = ref.keepAlive();

    ref.onDispose(() {
      _isDisposed = true;
      _cancelToken.cancel();
      _debounce?.cancel();
      link.close();
    });

    ref.onResume(onResume);
    ref.onCancel(onCancel);

    return _build();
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
    if (_isDisposed) return;
    state = const AsyncLoading();
    await _fetchData(rebuild: true);
  }

  Future<bool?> _resetState() async {
    if (_isDisposed) return null;
    return await _fetchData(rebuild: true);
  }

  void flagForResetOnResume() {
    state = const AsyncLoading();
    _shouldResetOnResume = true;
  }

  Future<bool?> onRefresh() async => await _fetchData(rebuild: true);

  Future<bool?> onFetch() async => await _fetchData(rebuild: false);

  Future<bool?> _fetchData({required bool rebuild}) async {
    if (_isFetching) return null;

    _page++;

    if (rebuild) {
      _page = initPage;
    } else if (state.value!.data.length >= state.value!.totalCount) {
      return null;
    }
    _isFetching = true;

    try {
      final result = await _build();

      if (rebuild) {
        state = AsyncData(result);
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
        if (!state.hasValue) {
          state = AsyncValue.error(e, st);
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          final message = rebuild
              ? 'There was an error updating this page.'
              : 'There was an error fetching more data.';
          showSnackBar(
            '$message Pls refresh or try again later.',
            SnackBarType.error,
          );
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
    state = const AsyncLoading();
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

  Future<void> _fetchData({required bool rebuild}) async {
    if (_isFetching) return;

    _page++;
    _isFetching = true;

    if (rebuild) {
      _page = initPage;
    } else if (state.value!.data.length >= state.value!.totalCount) {
      return;
    }

    try {
      final value = await _build(arg);
      state = AsyncValue.data(value);
    } catch (e, st) {
      if (e is DioException && CancelToken.isCancel(e)) {
        if (!rebuild) _page = initPage;
      } else {
        state = AsyncValue.error(e, st);
        _page = initPage;
      }
    } finally {
      _isFetching = false;
    }
  }
}
