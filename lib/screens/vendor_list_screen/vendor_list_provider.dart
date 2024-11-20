import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/models/vendor_service.dart';
import '../../utils/geolocation.dart';
import '../../utils/providers.dart';

class _State {
  _State({
    this.vendorServices = const [],
  });

  final List<VendorService> vendorServices;

  _State copyWith({
    List<VendorService>? vendorServices,
  }) {
    return _State(
      vendorServices: vendorServices ?? this.vendorServices,
    );
  }
}

class _AsyncNotifier extends FamilyAsyncNotifier<_State, int> {
  late final apiService = ref.read(apiServiceProvider);

  @override
  Future<_State> build(int arg) async {
    double? latitude;
    double? longitude;
    if (ref.read(userProfileProvider)!.isGuest) {
      // Get user Geolocation
      final position = await getUserLocation();
      latitude = position.latitude;
      longitude = position.longitude;
    }

    final vendorServices = await apiService.services.getVendorServices(
      serviceId: arg,
      latitude: latitude,
      longitude: longitude,
    );

    return _State(
      vendorServices: vendorServices,
    );
  }

  void refresh() {
    apiService;
    state;
  }
}

final vendorListFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, _State, int>(
        _AsyncNotifier.new);
