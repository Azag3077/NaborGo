import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/service.dart';
import '../../data/network/api_services/services.dart';
import '../../pages/vendors/page.dart';
import '../../routers/app_routes.dart';
import 'search_screen_state.dart';

class _AsyncNotifier extends AutoDisposeNotifier<SearchState> {
  int _pageNumber = 0;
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
      searchTerm: state.searchTerm,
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
      searchTerm: state.searchTerm,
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
    state = state.copyWith(searchTerm: value);
    fetchInitial();
  }

  Future<void> retry() async {
    state = state.copyWith(searchTerm: '', services: []);
    await fetchInitial();
  }

  void onQuickRequest(BuildContext context, int id) {
    pushNamed(context, VendorsPage.routeName, arguments: id);
  }
}

final searchServicesFutureNotifierProvider =
    NotifierProvider.autoDispose<_AsyncNotifier, SearchState>(
        _AsyncNotifier.new);
