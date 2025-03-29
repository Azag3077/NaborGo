import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/help_feed/provider.dart';
import '../../../pages/notification/page.dart';
import '../../../pages/vendors/page.dart';
import '../../navigation_bar_screen/provider.dart';
import '../../search_screen/search_screen_provider.dart';

class _State {
  _State({
    this.quickServices = const ServicesData(),
  });

  final ServicesData quickServices;

  _State copyWith({
    ServicesData? quickServices,
  }) {
    return _State(
      quickServices: quickServices ?? this.quickServices,
    );
  }
}

class _AsyncNotifier extends AsyncNotifier<_State> {
  @override
  Future<_State> build() async {
    final quickServices = await ServicesController.getServices();
    return _State(quickServices: quickServices);
  }

  Future<void> onQuickRequest(BuildContext context, Service service) async {
    ref.invalidateSelf();
    ref.read(searchServicesFutureNotifierProvider.notifier).invalidate();
    pushNamed(context, VendorsPage.routeName, arguments: service);
  }

  Position? _position;

  Future<void> _leftForExperiment() async {
    final position = await Geolocator.getCurrentPosition();
    if (_position != null) {
      final distance = Geolocator.distanceBetween(
        // 6.7410598,
        position.latitude,
        // 3.4108816,
        position.longitude,
        // 6.7440876,
        _position!.latitude,
        // 3.4077289,
        _position!.longitude,
      );
      log([position, distance.round(), distance].toString(), name: 'POSITION');
    }
    _position = position;
  }

  void onMoreQuickRequest(BuildContext context) =>
      pushNamed(context, AppRoutes.search.routeName);

  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    ref.invalidate(helpFeedPageProvider(null));
  }

  void onBellIcon(BuildContext context) =>
      pushNamed(context, NotificationPage.routeName);

  void onPostFeed() =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(2);
}

final customerHomeFutureProvider =
    AsyncNotifierProvider<_AsyncNotifier, _State>(_AsyncNotifier.new);
