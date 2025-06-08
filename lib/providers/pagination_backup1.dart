import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod/riverpod.dart';

const int initPage = 1;

class PaginatedResponse<T> {
  final List<T> data;
  final int totalCount;

  PaginatedResponse({required this.data, required this.totalCount});

  PaginatedResponse<T> copyWith({List<T>? data}) =>
      PaginatedResponse(data: data ?? this.data, totalCount: totalCount);
}

class PaginatedResponseWithExtra<T, E> {
  final List<T> data;
  final int totalCount;
  final E? extra;

  PaginatedResponseWithExtra({
    required this.data,
    required this.totalCount,
    this.extra,
  });

  PaginatedResponseWithExtra<T, E> copyWith({
    List<T>? data,
    E? extra,
  }) =>
      PaginatedResponseWithExtra(
          data: data ?? this.data,
          totalCount: totalCount,
          extra: extra ?? this.extra);
}

/// This class holds the pagination logic and state.
/// It is *not* a notifier itself, just a helper controller.
class PaginationController<T, E> {
  final Future<PaginatedResponseWithExtra<T, E>> Function({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) fetchData;

  PaginationController({required this.fetchData});

  int _page = initPage;
  bool _isFetching = false;
  String _search = '';
  CancelToken _cancelToken = CancelToken();
  Timer? _debounce;

  /// The current AsyncValue state
  AsyncValue<PaginatedResponseWithExtra<T, E>> state =
      const AsyncValue.loading();

  /// Build initial page
  Future<PaginatedResponseWithExtra<T, E>> build() async {
    final result = await fetchData(
        page: _page, search: _search, cancelToken: _cancelToken);
    return result;
  }

  void onSearchChanged(String query, void Function() onRefresh) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _cancelToken.cancel();
      _cancelToken = CancelToken();
      _search = query;
      _isFetching = false;
      onRefresh();
    });
  }

  Future<void> onRetry(
      void Function(AsyncValue<PaginatedResponseWithExtra<T, E>>)
          setState) async {
    setState(const AsyncLoading());
    await _fetchData(setState, rebuild: true);
  }

  Future<void> onRefresh(
      void Function(AsyncValue<PaginatedResponseWithExtra<T, E>>)
          setState) async {
    await _fetchData(setState, rebuild: true);
  }

  Future<void> onFetch(
      void Function(AsyncValue<PaginatedResponseWithExtra<T, E>>)
          setState) async {
    await _fetchData(setState, rebuild: false);
  }

  Future<void> _fetchData(
      void Function(AsyncValue<PaginatedResponseWithExtra<T, E>>) setState,
      {required bool rebuild}) async {
    if (_isFetching) return;

    if (rebuild) {
      _page = initPage;
    } else {
      if ((state.value?.data.length ?? 0) >= (state.value?.totalCount ?? 0)) {
        return;
      }
      _page++;
    }

    _isFetching = true;

    try {
      final result = await fetchData(
          page: _page, search: _search, cancelToken: _cancelToken);
      final previousData = rebuild ? <T>[] : (state.value?.data ?? []);
      final combinedData = [...previousData, ...result.data];
      final newValue = result.copyWith(data: combinedData);
      setState(AsyncValue.data(newValue));
      state = AsyncValue.data(newValue);
    } catch (e, st) {
      if (e is DioException && CancelToken.isCancel(e)) {
        if (!rebuild) _page = initPage;
      } else {
        setState(AsyncValue.error(e, st));
        state = AsyncValue.error(e, st);
        _page = initPage;
      }
    } finally {
      _isFetching = false;
    }
  }

  void dispose() {
    _debounce?.cancel();
    _cancelToken.cancel();
  }
}

/// Non-family notifier example
class PaginatedAsyncNotifier<T, E>
    extends AsyncNotifier<PaginatedResponseWithExtra<T, E>> {
  late PaginationController<T, E> controller;

  @override
  Future<PaginatedResponseWithExtra<T, E>> build() async {
    controller = PaginationController<T, E>(fetchData: fetchData);
    ref.onDispose(() => controller.dispose());

    final value = await controller.build();
    state = AsyncValue.data(value);
    return value;
  }

  Future<PaginatedResponseWithExtra<T, E>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) {
    // You must override this in subclasses
    throw UnimplementedError();
  }

  void onSearchChanged(String query) =>
      controller.onSearchChanged(query, () => refresh());

  Future<void> onRetry() => controller.onRetry((val) => state = val);

  Future<void> refresh() => controller.onRefresh((val) => state = val);

  Future<void> fetchMore() => controller.onFetch((val) => state = val);
}

/// Family notifier example
class PaginatedFamilyAsyncNotifier<T, E, Arg>
    extends FamilyAsyncNotifier<PaginatedResponseWithExtra<T, E>, Arg> {
  late PaginationController<T, E> controller;
  late Arg arg;

  @override
  Future<PaginatedResponseWithExtra<T, E>> build(Arg arg) async {
    this.arg = arg;
    controller = PaginationController<T, E>(
        fetchData: ({required page, required search, required cancelToken}) {
      return fetchData(
          page: page, search: search, cancelToken: cancelToken, arg: arg);
    });
    ref.onDispose(() => controller.dispose());

    final value = await controller.build();
    state = AsyncValue.data(value);
    return value;
  }

  Future<PaginatedResponseWithExtra<T, E>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
    required Arg arg,
  }) {
    // You must override this in subclasses
    throw UnimplementedError();
  }

  void onSearchChanged(String query) =>
      controller.onSearchChanged(query, () => refresh());

  Future<void> onRetry() => controller.onRetry((val) => state = val);

  Future<void> refresh() => controller.onRefresh((val) => state = val);

  Future<void> fetchMore() => controller.onFetch((val) => state = val);
}
