import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../utils/providers.dart';
import '../../core/services/fcm_helper.dart';
import '../../core/services/geolocator_handler.dart';
import '../../data/network/api_services/user.dart';
import '../../pages/help_feed/tabs/community/provider.dart';
import '../../pages/help_feed/tabs/my_post/provider.dart';
import '../../pages/help_feed/tabs/my_responses/provider.dart';
import '../../pages/post_request/page.dart';
import '../../routers/app_routes.dart';
import '../orders_screen/customer/provider.dart';
import '../orders_screen/vendor/provider.dart';

class _Notifier extends AutoDisposeNotifier<int> {
  final _geolocatorHandler = GeolocatorHandler();

  // final _notificationHandler = NotificationHandler();

  @override
  int build() {
    _initState();
    return 0;
  }

  Future<void> _initState() async {
    ref.onDispose(_onDispose);
    await Future.delayed(const Duration(seconds: 1));
    await notificationPermission();
    await geolocatorPermission();
  }

  void _onDispose() {
    _geolocatorHandler.onDispose();

    ref.invalidate(communityTabProvider);
    ref.invalidate(myPostTabProvider);
    ref.invalidate(myResponseTabProvider);
    ref.invalidate(customerOrdersPageProvider);
    ref.invalidate(openedCardsStateProvider);
  }

  Future<void> geolocatorPermission() async =>
      await _geolocatorHandler.getPositionStream(_updateUserCoordinate);

  Future<void> notificationPermission() async => await FCMHelper.initialize();

  Future<void> _updateUserCoordinate(Position? position) async {
    ref.read(positionStateProvider.notifier).state = position;
    final isGuest = ref.watch(userProfileProvider)!.isGuest;
    if (isGuest || position == null) return;

    await UserApiService.updateCoordinates(position);
  }

  void updatePageIndex(BuildContext context, int index) {
    if (index == 2) return navigateToPostScreen(context);

    state = index;
  }

  void navigateToPostScreen(BuildContext context) =>
      pushNamed(context, PostRequestPage.routeName);
}

final navigationScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);
