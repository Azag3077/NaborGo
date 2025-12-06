import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/vendor_service.dart';
import '../../data/network/api_response.dart';
import '../../data/network/api_services/services.dart';
import '../../routers/app_routes.dart';
import '../../utils/paginated_provider.dart';
import '../vendor_profile/page.dart';
import 'page.dart';

class _AsyncNotifier extends PaginatedNotifier<VendorService, (int, String)> {
  @override
  void onResume() {
    debugPrint('DEBUG: VendorProvider onResume called');
    onRefresh();
  }

  @override
  Future<PaginatedResponse<VendorService>> fetchData({
    required int pageNumber,
    required int pageSize,
  }) async {
    /// Get selected address (if any)
    final selectedAddress = ref.read(selectedLocationAddressProvider);
    
    /// Get coordinates (either from selected address or current location)
    final coordinates = await ref.read(selectedLocationCoordinatesProvider(selectedAddress).future);
    final latitude = coordinates.$1;
    final longitude = coordinates.$2;

    print('DEBUG: Fetching vendors with coordinates:');
    print('  Selected Address: $selectedAddress');
    print('  Latitude: $latitude');
    print('  Longitude: $longitude');
    print('  Service ID: ${arg.$1}');

    return await ServicesController.getVendorServices(
      serviceId: arg.$1,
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
      arguments: (vendorService, arg.$1, arg.$2), // Pass vendorService, serviceId, and agentNoun
    );
  }
}

final vendorsFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<VendorService>, (int, String)>(
        _AsyncNotifier.new);
