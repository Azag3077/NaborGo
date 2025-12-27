import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../utils/providers.dart';
import '../../core/services/background_location_service.dart';
import '../../core/services/fcm_helper.dart';
import '../../core/services/geolocator_handler.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/user.dart';
import '../../pages/offer_help/page.dart';
import '../../pages/post_request/page.dart';
import 'bottom_nav_visibility_provider.dart';

class _Notifier extends Notifier<int> {
  final _geolocatorHandler = GeolocatorHandler();
  final _backgroundLocationService = BackgroundLocationService();

  @override
  int build() {
    ref.keepAlive();
    _initState();
    return 0;
  }

  Future<void> _initState() async {
    ref.onDispose(_onDispose);
    await Future.delayed(const Duration(seconds: 1));
    await notificationPermission();
    await geolocatorPermission();
    await _initBackgroundLocationService();
  }

  void _onDispose() {
    _geolocatorHandler.onDispose();
    _backgroundLocationService.stopService();
  }

  Future<void> _initBackgroundLocationService() async {
    try {
      await _backgroundLocationService.initialize();

      // Start background location service ONLY for vendors (not customers)
      final userProfile = ref.read(userProfileProvider);
      final isGuest = userProfile?.isGuest ?? true;
      final isVendor = userProfile?.roleNames.first.isVendor ?? false;

      if (!isGuest && isVendor) {
        await _backgroundLocationService.startService();
        debugPrint(
            '[NavigationBar] Background location service started for vendor');
      } else {
        debugPrint(
            '[NavigationBar] Background location service NOT started (customer or guest)');
      }
    } catch (e) {
      debugPrint('[NavigationBar] Failed to init background location: $e');
    }
  }

  Future<void> geolocatorPermission() async =>
      await _geolocatorHandler.getPositionStream(_updateUserCoordinate);

  Future<void> notificationPermission() async =>
      await FCMHelper.requestPermission();

  Future<void> _updateUserCoordinate(Position? position) async {
    // Validate coordinates before storing
    if (position != null && position.latitude == position.longitude) {
      debugPrint('Warning: Invalid coordinates detected (lat == long), retrying...');
      
      // Try to get fresh position
      await Future.delayed(const Duration(milliseconds: 500));
      try {
        final retryPosition = await Geolocator.getCurrentPosition();
        if (retryPosition.latitude != retryPosition.longitude) {
          position = retryPosition;
          debugPrint('Retry successful: Got valid coordinates');
        } else {
          // Still invalid, try once more
          debugPrint('First retry failed, trying again...');
          await Future.delayed(const Duration(milliseconds: 500));
          final secondRetry = await Geolocator.getCurrentPosition();
          if (secondRetry.latitude != secondRetry.longitude) {
            position = secondRetry;
            debugPrint('Second retry successful: Got valid coordinates');
          } else {
            debugPrint('Error: Still invalid coordinates after 2 retries, skipping update');
            return;
          }
        }
      } catch (e) {
        debugPrint('Error getting fresh position: $e, skipping update');
        return;
      }
    }
    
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
      // Invalidate the order details unread count when navigating to orders tab
      ref.invalidate(orderDetailsUnreadCountProvider);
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
    NotifierProvider<_Notifier, int>(_Notifier.new);

final orderTabInitialIndexProvider = StateProvider<int>((_) => 0);
