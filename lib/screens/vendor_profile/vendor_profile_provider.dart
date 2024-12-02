import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../constants/text_constants.dart';
import '../../models/review.dart';
import '../../routers/app_routes.dart';
import '../../services/models/vendor_profile.dart';
import '../../utils/dail_contact.dart';
import '../../utils/providers.dart';
import '../media_display/models/media.dart';
import '../media_display/page.dart';
import 'components/bottom_sheet.dart';
import 'components/dialog.dart';

class _AsyncProfileNotifier extends FamilyAsyncNotifier<VendorProfile, String> {
  @override
  Future<VendorProfile> build(String arg) async {
    final apiService = await ref.read(apiServiceProvider.future);
    return await apiService.services.getVendorProfile(arg);
  }

  void onTapImage(BuildContext context, String imageUrl) {
    pushNamed(
      context,
      AppRoutes.mediaDisplay.routeName,
      arguments: MediaDisplayPageArgs(
        heroTag: imageUrl,
        medias: <Media>[
          Media(title: 'Profile Image', path: imageUrl),
        ],
      ),
    );
  }

  void onChat(BuildContext context, String userId) =>
      pushNamed(context, AppRoutes.chat.routeName, arguments: userId);

  void onContact(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: Work4MeText.callVendor,
          pryButtonText: Work4MeText.inAppCall,
          secButtonText: Work4MeText.dialNumber,
          onPryButton: () {},
          onSecButton: () {
            pop(context);
            dialContact('123456789');
          },
        );
      },
    );
  }

  Future<void> onRequest(BuildContext context) async {
    final user = ref.read(userProfileProvider);

    if (user!.isGuest) {
      return showAdaptiveDialog(
        context: context,
        builder: (_) => const GuestSigninDialog(),
      );
    }

    Future<void> book() async {
      final apiService = await ref.read(apiServiceProvider.future);
      await apiService.services.orderVendor(arg);
    }

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: Work4MeText.requestVendor,
          pryButtonText: Work4MeText.immediately,
          secButtonText: Work4MeText.bookADate,
          onPryButton: book,
          onSecButton: () => _onBookADate(context),
        );
      },
    );
  }

  Future<void> _delay() async =>
      await Future.delayed(const Duration(milliseconds: 300));

  Future<void> _onBookADate(BuildContext context) async {
    pop(context);
    await _delay();
    if (!context.mounted) return;

    final controller = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BookADateBottomSheet(
        controller: controller,
        onConfirmBooking: () => _onConfirmBooking(context),
      ),
    );
    await _delay();
    controller.dispose();
  }

  Future<void> _onConfirmBooking(BuildContext context) async {
    pop(context);
    await _delay();
    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SuccessfulBottomSheet(
        onBackToHome: () => popUntil(context, AppRoutes.navigation.routeName),
      ),
    );
  }
}

final vendorProfileFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncProfileNotifier, VendorProfile, String>(
        _AsyncProfileNotifier.new);

class _AsyncReviewsNotifier extends FamilyAsyncNotifier<List<Review>, String> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;

  @override
  Future<List<Review>> build(String arg) async {
    final apiService = await ref.read(apiServiceProvider.future);
    final result = await apiService.services.getVendorReviews(
      id: arg,
      // searchTerm: searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _pageNumber++;
    _totalCount = result.totalCount;
    return [...state.value ?? [], ...result.reviews];
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      ref.invalidate(vendorReviewsFutureNotifierProvider);
    }
    return true;
  }

  void refresh() {
    state = const AsyncLoading();
    ref.invalidate(vendorReviewsFutureNotifierProvider);
  }

  Future<void> onService(BuildContext context, String id) async {
    pushNamed(
      context,
      AppRoutes.vendorProfile.routeName,
      arguments: id,
    );
  }
}

final vendorReviewsFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncReviewsNotifier, List<Review>, String>(
        _AsyncReviewsNotifier.new);
