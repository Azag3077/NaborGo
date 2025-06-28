import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../utils/providers.dart';
import '../../core/services/fcm_helper.dart';
import '../../core/services/geolocator_handler.dart';
import '../../data/enums.dart';
import '../../data/network/api_services/user.dart';
import '../../pages/help_feed/community/provider.dart';
import '../../pages/help_feed/my_post/provider.dart';
import '../../pages/help_feed/my_responses/provider.dart';
import '../../pages/offer_help/page.dart';
import '../../pages/post_request/page.dart';
import '../orders_screen/customer/provider.dart';

class _Notifier extends AutoDisposeNotifier<int> {
  final _geolocatorHandler = GeolocatorHandler();

  // final _notificationHandler = NotificationHandler();

  @override
  int build() {
    _initState();
    return 0;
  }

  Future<void> _initState() async {
    if (ref.exists(communityTabProvider)) {
      ref.read(communityTabProvider.notifier).resetState();
    }
    if (ref.exists(myPostTabProvider)) {
      ref.read(myPostTabProvider.notifier).resetState();
    }
    if (ref.exists(myResponseTabProvider)) {
      ref.read(myResponseTabProvider.notifier).resetState();
    }
    for (var tab in [null, ...OrderTab.values]) {
      final provider = customerOrdersPageProvider(tab);
      if (ref.exists(provider)) ref.read(provider.notifier).onRefresh();
    }

    ref.onDispose(_onDispose);
    await Future.delayed(const Duration(seconds: 1));
    await notificationPermission();
    await geolocatorPermission();
  }

  void _onDispose() {
    _geolocatorHandler.onDispose();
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

  void updatePageIndex(int index, [BuildContext? context]) {
    if (index == 2) return showPostBottomSheet(context!).ignore();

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
      enableDrag: false,
      useSafeArea: true,
      showDragHandle: true,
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
    int id, {
    String? price,
    String? response,
    List<String>? fileUris,
  }) async {
    showModalBottomSheet(
      context: context,
      enableDrag: false,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => OfferHelpPage(
        postId: id,
        price: price ?? '',
        response: response ?? '',
        fileUris: fileUris ?? [],
      ),
    );
  }
}

final navigationScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);
