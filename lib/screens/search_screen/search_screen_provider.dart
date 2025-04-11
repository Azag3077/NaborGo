import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/service.dart';
import '../../data/network/api_services/services.dart';
import '../../pages/vendors/page.dart';
import '../../routers/app_routes.dart';
import 'search_screen_state.dart';

class _AsyncNotifier extends Notifier<SearchState> {
  int _pageNumber = 0;
  String _searchTerm = '';
  final int _pageSize = 20;
  int _totalCount = 0;

  @override
  SearchState build() {
    return SearchState(services: []);
  }

  Future<void> fetchInitial() async {
    _pageNumber = 0;
    _totalCount = 0;
    state = state.copyWith(services: [], isFetching: true);

    final result = await ServicesController.getServices(
      searchTerm: _searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _totalCount = result.totalCount;
    _pageNumber++;

    state = state.copyWith(
      services: result.services,
      isFetching: false,
      hasMore: result.services.length < _totalCount,
    );
  }

  Future<void> fetchNextPage() async {
    if (state.isFetching || !state.hasMore) return;

    state = state.copyWith(isFetching: true);

    final result = await ServicesController.getServices(
      searchTerm: _searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _totalCount = result.totalCount;
    _pageNumber++;

    state = state.copyWith(
      services: [...state.services, ...result.services],
      isFetching: false,
      hasMore: state.services.length + result.services.length < _totalCount,
    );
  }

  void onChanged(String value) {
    _searchTerm = value;
    fetchInitial();
  }

  Future<void> retry() async {
    await fetchInitial();
  }

  void onQuickRequest(BuildContext context, int id) {
    pushNamed(context, VendorsPage.routeName, arguments: id);
  }
}


class _AsyncNotifier1 extends AsyncNotifier<List<Service>> {
  int _totalCount = 0;
  int _pageNumber = 0;
  String _searchTerm = '';
  final _data = <Service>[];
  final int _pageSize = 20;
  bool _isFetching = false;
  bool _hasMore = true;

  /// Public getters so the UI can read these values
  bool get isFetching => _isFetching;
  bool get hasMoreData => _hasMore;

  @override
  Future<List<Service>> build() async {
    _pageNumber = 0;
    _data.clear();
    _hasMore = true;
    return _fetchData();
  }

  /// Called internally by both build() and fetchNextPage
  Future<List<Service>> _fetchData() async {
    if (_isFetching || !_hasMore) return _data;

    _isFetching = true;

    final result = await ServicesController.getServices(
      searchTerm: _searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _totalCount = result.totalCount;
    _hasMore = _data.length + result.services.length < _totalCount;
    _pageNumber++;
    _isFetching = false;

    state = AsyncData(_data..addAll(result.services));
    return state.value!;
  }

  /// Public method used in scroll listener
  Future<void> fetchNextPage() async {
    await _fetchData();
  }

  void onChanged(String value) {
    _searchTerm = value;
    _pageNumber = 0;
    _data.clear();
    _hasMore = true;
    ref.invalidateSelf();
  }

  Future<void> retry() async {
    _pageNumber = 0;
    _data.clear();
    _hasMore = true;
    state = const AsyncLoading();
    await _fetchData();
  }

  void onQuickRequest(BuildContext context, int id) {
    pushNamed(context, VendorsPage.routeName, arguments: id);
  }
}

//final searchServicesFutureNotifierProvider =
  //  AsyncNotifierProvider<_AsyncNotifier, List<Service>>(_AsyncNotifier.new);

final searchServicesFutureNotifierProvider =
    NotifierProvider<_AsyncNotifier, SearchState>(
        _AsyncNotifier.new);