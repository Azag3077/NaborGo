import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/network/api_response.dart';

int initPage = 0;

abstract class PaginatedAsyncNotifier<T>
    extends AsyncNotifier<PaginatedResponse<T>> {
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
      Future.microtask(() => onRefresh());
      _search = '';
    }
  }

  @override
  Future<PaginatedResponse<T>> build() async {
    ref.onResume(onResume);
    ref.onCancel(onCancel);

    return _build();
  }

  Future<PaginatedResponse<T>> _build() async {
    final result = await fetchData(
      page: _page,
      search: _search,
      cancelToken: _cancelToken,
    );

    final previousData = _page == initPage ? [] : state.value!.data;

    return result.copyWith(data: [...previousData, ...result.data]);
  }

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
    state = const AsyncLoading();
    await _fetchData(rebuild: true);
  }

  Future<void> onRefresh() async => await _fetchData(rebuild: true);

  Future<void> onFetch() async => await _fetchData(rebuild: false);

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
      state = AsyncValue.data(await _build());
    } catch (e, st) {
      if (e is DioException && CancelToken.isCancel(e)) {
        if (!rebuild) _page--;
      } else {
        state = AsyncValue.error(e, st);
        _page--;
      }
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
        if (!rebuild) _page--;
      } else {
        state = AsyncValue.error(e, st);
        _page--;
      }
    } finally {
      _isFetching = false;
    }
  }
}
