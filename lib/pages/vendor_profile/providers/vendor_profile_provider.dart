import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/spinner.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/user.dart';
import '../../../data/models/vendor_profile.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/account/provider.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/media_display/models/media.dart';
import '../../../screens/media_display/page.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/toast.dart';
import '../components/bottom_sheet.dart';

class _AsyncProfileNotifier extends FamilyAsyncNotifier<VendorProfile, String> {
  @override
  Future<VendorProfile> build(String arg) async {
    return VendorProfile(
      id: 'id',
      name: 'Glitz Makeup Studio',
      description: 'Glitz Make Up Studio is a '
          'lorem ipsum text that goes for long. '
          'Glitz Make Up Studio is a lorem ipsum '
          'text that goes for long. Glitz Make Up Studio '
          'is a lorem ipsum text that goes for long.',
      vendor: Vendor(
        id: 12,
        user: UserProfile(
          id: 'id',
          firstName: 'firstName',
          lastName: 'lastName',
          email: 'email',
          phoneNumber: 'phoneNumber',
          photoFileUri: Work4MeAssetsPath.order,
          createdOn: DateTime.now(),
          roleNames: [Role.vendor],
        ),
      ),
      medias: [
        Work4MeAssetsPath.johnDoe,
        Work4MeAssetsPath.profile,
        Work4MeAssetsPath.profileImg,
      ],
    );
    return await ServicesController.getVendorProfile(arg);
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

  //TODO: Currently not in use
  void onChat(BuildContext context, String userId) =>
      pushNamed(context, AppRoutes.chat.routeName, arguments: userId);

  //TODO: Currently not in use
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
    if (ref.read(profileNotifierProvider.notifier).isGuestUser(context)) return;

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: Work4MeText.requestVendor,
          pryButtonText: Work4MeText.immediately,
          secButtonText: Work4MeText.bookADate,
          onPryButton: () => _handleRequest(context),
          onSecButton: () => _onBookADate(context),
        );
      },
    );
  }

  Future<void> _delay() async =>
      await Future.delayed(const Duration(milliseconds: 300));

  Future<void> _handleRequest(
    BuildContext context, [
    DateTime? scheduledDate,
    String? comment,
  ]) async {
    pop(context);
    showSpinnerDialog(context, canPop: false);

    final response = await OrdersController.orderVendor(
      id: arg,
      comment: comment,
      scheduledDate: scheduledDate,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);

    if (response.hasData) return _handleSuccess(context);
  }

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
        onConfirmOrder: (selectedDate) =>
            _handleRequest(context, selectedDate, controller.text),
      ),
    );
    await _delay();
    controller.dispose();
  }

  Future<void> _handleSuccess(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (_) => SuccessfulBottomSheet(
        onBackToHome: () => popUntil(context, AppRoutes.navigation.routeName),
      ),
    );
  }
}

final vendorProfileFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncProfileNotifier, VendorProfile, String>(
        _AsyncProfileNotifier.new);
