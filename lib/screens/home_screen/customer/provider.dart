import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/help_feed/tabs/community/provider.dart';
import '../../../pages/notification/page.dart';
import '../../../pages/post_request/page.dart';
import '../../../pages/vendors/page.dart';
import '../../search_screen/search_screen_provider.dart';

class _Provider {
  _Provider(this.ref);

  final Ref ref;

  Future<void> onQuickRequest(BuildContext context, Service service) async {
    pushNamed(context, VendorsPage.routeName, arguments: service);
    Future.delayed(const Duration(seconds: 1), () {
    ref.invalidate(customerHomeFutureProvider);
    ref.read(searchServicesFutureNotifierProvider.notifier).fetchInitial();
    });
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

  Future<void> onRetry() async {
    ref.read(communityTabProvider.notifier).onRetry();
    ref.invalidate(customerHomeFutureProvider);
  }

  Future<void> refresh() async {
    return ref.refresh(customerHomeFutureProvider);
  }

  void onBellIcon(BuildContext context) =>
      pushNamed(context, NotificationPage.routeName);

  void onPostFeed(BuildContext context) =>
      pushNamed(context, PostRequestPage.routeName);
}

final customerHomeFutureProvider1 = Provider((ref) => _Provider(ref));

final customerHomeFutureProvider = FutureProvider<ServicesData>(
    (ref) async => await ServicesController.getServices(pageSize: 20));
