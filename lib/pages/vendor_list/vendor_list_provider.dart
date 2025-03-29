import 'dart:async';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/asset_path.dart';
import '../../data/models/vendor_service.dart';
import '../../data/network/api_response.dart';
import '../../data/network/api_services/services.dart';
import '../../routers/app_routes.dart';
import '../../utils/paginated_provider.dart';
import '../../utils/providers.dart';
import '../vendor_profile/page.dart';

class _AsyncNotifier extends PaginatedNotifier<VendorService, int> {
  @override
  void onResume() => onRefresh();

  @override
  Future<PaginatedResponse<VendorService>> fetchData({
    required int pageNumber,
    required int pageSize,
  }) async {
    /// Get user coordinate
    final position = ref.read(positionStateProvider);
    final latitude = position?.latitude;
    final longitude = position?.longitude;

    // Todo:: Remove this code up
    const datLen = 63;
    final lstLen = min(pageSize, datLen - (pageNumber * pageSize));
    final data = List.generate(lstLen, (index) {
      return VendorService(
        id: 'id $index',
        name: 'name',
        rating: 3,
        totalReviewCount: 32,
        minutesToArrive: const Duration(minutes: 23),
        photoUri: Work4MeAssetsPath.johnDoe,
        completedJobCount: 23,
      );
    });

    await Future.delayed(const Duration(seconds: 2));
    return PaginatedResponse<VendorService>(totalCount: datLen, data: data);

    return await ServicesController.getVendorServices(
      serviceId: arg,
      latitude: latitude,
      longitude: longitude,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  Future<void> onVendorService(
    BuildContext context,
    VendorService vendorService,
  ) async {
    pushNamed(
      context,
      VendorProfilePage.routeName,
      arguments: vendorService,
    );
  }
}

final vendorListFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<VendorService>, int>(
        _AsyncNotifier.new);
