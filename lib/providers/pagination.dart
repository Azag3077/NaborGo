import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/network/api_response.dart';

int initPage = 0;

abstract class PaginatedAsyncNotifier<T>
    extends AsyncNotifier<PaginatedResponse<T>> {
  int _page = initPage;
  bool _isFetching = false;

  Future<PaginatedResponse<T>> fetchData(int page);

  void onResume() => {};

  @override
  Future<PaginatedResponse<T>> build() async {
    ref.onResume(onResume);

    final result = await fetchData(_page);

    final previousData = _page == initPage ? [] : state.value!.data;

    return result.copyWith(data: [...previousData, ...result.data]);
  }

  Future<void> onRetry() async => await _fetchData(rebuild: true);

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

    state = await AsyncValue.guard(build, (e) {
      _isFetching = false;
      _page--;
      return false;
    });

    _isFetching = false;
  }
}

abstract class PaginatedFamilyAsyncNotifier<T, Arg>
    extends FamilyAsyncNotifier<PaginatedResponse<T>, Arg> {
  int _page = initPage;
  bool _isFetching = false;

  Future<PaginatedResponse<T>> fetchData(int page);

  void onResume() => {};

  @override
  Future<PaginatedResponse<T>> build(Arg arg) async {
    ref.onResume(onResume);

    final result = await fetchData(_page);

    final previousData = _page == initPage ? [] : state.value!.data;

    return result.copyWith(data: [...previousData, ...result.data]);
  }

  Future<void> onRetry() async => await _fetchData(rebuild: true);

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

    state = await AsyncValue.guard(() async => await build(arg), (e) {
      _isFetching = false;
      _page--;
      return false;
    });

    _isFetching = false;
  }
}
