import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../utils/providers.dart';
import '../../core/services/fcm_helper.dart';
import '../../core/services/geolocator_handler.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/user.dart';
import '../../pages/offer_help/page.dart';
import '../../pages/post_request/page.dart';
import 'bottom_nav_visibility_provider.dart';

class _Notifier extends AutoDisposeNotifier<int> {
  final _geolocatorHandler = GeolocatorHandler();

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

  void _onDispose() => _geolocatorHandler.onDispose();

  Future<void> geolocatorPermission() async =>
      await _geolocatorHandler.getPositionStream(_updateUserCoordinate);

  Future<void> notificationPermission() async =>
      await FCMHelper.requestPermission();

  Future<void> _updateUserCoordinate(Position? position) async {
    ref.read(positionStateProvider.notifier).state = position;
    final isGuest = ref.watch(userProfileProvider)!.isGuest;
    if (isGuest || position == null) return;

    await UserApiService.updateCoordinates(position);
  }

  void updatePageIndex(int index, [BuildContext? context, int tabIndex = 0]) {
    if (index == 2) {
      final userProfile = ref.read(userProfileProvider);
      if (userProfile!.roleNames.first.isCurrentUserCustomer) {
        return showPostBottomSheet(context!).ignore();
      }
    }

    if (index == 4) {
      ref.read(orderTabInitialIndexProvider.notifier).state = tabIndex;
    }

    // Always show bottom nav when switching away from community/help feed tab
    // For community tab (index 1), the scroll listener will control visibility
    if (index != 1 && state == 1) {
      ref.read(bottomNavVisibilityProvider.notifier).state = true;
    }

    state = index;
  }

  Future<void> showPostBottomSheet(
    BuildContext context, {
    int? id,
    String? title,
    String? content,
    List<String>? fileUris,
  }) async {
    showModalBottomSheet(
      context: context,
      enableDrag: true,
      useSafeArea: true,
      showDragHandle: false,
      isScrollControlled: true,
      builder: (_) => PostRequestPage(
        id: id,
        title: title ?? '',
        content: content ?? '',
        fileUris: fileUris ?? [],
      ),
    );
  }

  Future<void> showOfferBottomSheet(
    BuildContext context,
    int id,
    bool pageIsActive, {
    Offer? offer,
  }) async {
    showModalBottomSheet(
      context: context,
      enableDrag: true,
      useSafeArea: true,
      showDragHandle: false,
      isScrollControlled: true,
      builder: (_) => OfferHelpPage(
        postId: id,
        offer: offer,
        pageIsActive: pageIsActive,
      ),
    );
  }
}

final navigationScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

final orderTabInitialIndexProvider = StateProvider.autoDispose<int>((_) => 0);
