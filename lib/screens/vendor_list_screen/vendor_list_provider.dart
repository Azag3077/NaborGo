import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/vendor_service.dart';
import '../../data/network/api_services/services.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';

class _AsyncNotifier extends FamilyAsyncNotifier<List<VendorService>, int> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;
  bool _isRefreshing = false;

  @override
  Future<List<VendorService>> build(int arg) async {
    ref.onResume(onRefresh);

    double? latitude;
    double? longitude;
    if (ref.read(userProfileProvider)!.isGuest) {
      /// Get user Geolocation
      final position = await ref.read(positionFutureProvider.future);
      latitude = position?.latitude;
      longitude = position?.longitude;
    }

    final result = await ServicesController.getVendorServices(
      serviceId: arg,
      latitude: latitude,
      longitude: longitude,
      // searchTerm: searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    final prevData = state.value ?? [];

    if (_isRefreshing) prevData.clear();
    _isRefreshing = false;

    _pageNumber++;
    _totalCount = result.totalCount;
    return [...prevData, ...result.services];
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      ref.invalidateSelf();
    }
    return true;
  }

  Future<void> onRefresh([bool showLoading = false]) async {
    _pageNumber = 0;
    if (showLoading) {
      state = const AsyncLoading();
    } else {
      _isRefreshing = true;
    }
    return await ref.refresh(vendorListFutureNotifierProvider(arg).future);
  }

  Future<void> onVendorService(
    BuildContext context,
    VendorService vendorService,
  ) async {
    pushNamed(
      context,
      AppRoutes.vendorProfile.routeName,
      arguments: vendorService,
    );
  }
}

final vendorListFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<VendorService>, int>(
        _AsyncNotifier.new);
