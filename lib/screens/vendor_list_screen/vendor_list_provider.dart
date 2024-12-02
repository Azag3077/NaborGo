import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../../services/models/vendor_service.dart';
import '../../utils/providers.dart';

class _AsyncNotifier extends FamilyAsyncNotifier<List<VendorService>, int> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;

  @override
  Future<List<VendorService>> build(int arg) async {
    ref.onResume(() {});
    double? latitude;
    double? longitude;
    if (ref.read(userProfileProvider)!.isGuest) {
      /// Get user Geolocation
      final position = await ref.read(positionFutureProvider.future);
      latitude = position?.latitude;
      longitude = position?.longitude;
    }
    
    final apiService = await ref.read(apiServiceProvider.future);
    final result = await apiService.services.getVendorServices(
      serviceId: arg,
      latitude: latitude,
      longitude: longitude,
      // searchTerm: searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _pageNumber++;
    _totalCount = result.totalCount;
    return [...state.value ?? [], ...result.services];
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      ref.invalidate(vendorListFutureNotifierProvider);
    }
    return true;
  }

  void refresh() {
    state = const AsyncLoading();
    ref.invalidate(vendorListFutureNotifierProvider);
  }

  Future<void> onService(BuildContext context, String id) async {
    pushNamed(
      context,
      AppRoutes.vendorProfile.routeName,
      arguments: id,
    );
  }
}

final vendorListFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<VendorService>, int>(
        _AsyncNotifier.new);
