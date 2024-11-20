import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../components/buttons.dart';
import '../../constants/text_constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/dail_contact.dart';
import '../../utils/providers.dart';
import '../media_display/models/media.dart';
import '../media_display/page.dart';
import 'components/bottom_sheet.dart';

class _State {
  _State();

  _State copyWith() => _State();
}

class VendorProfileScreenNotifier extends Notifier<_State> {
  @override
  _State build() {
    return _State();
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
        builder: (_) {
          return GuestSigninDialog();
        },
      );
    }

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: Work4MeText.requestVendor,
          pryButtonText: Work4MeText.immediately,
          secButtonText: Work4MeText.bookADate,
          onPryButton: () {},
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

final vendorProfileNotifierProvider =
    NotifierProvider<VendorProfileScreenNotifier, _State>(
        VendorProfileScreenNotifier.new);

class GuestSigninDialog extends StatelessWidget {
  const GuestSigninDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Acton required'),
      content: Text('You have to be signed-in before you can make any request'),
      actions: <Widget>[
        CustomFilledButton(
          text: 'Yes, Sign me up now',
          onPressed: () =>
              popUntil(context, AppRoutes.selectUserType.routeName),
        ),
        SizedBox(height: 12.0.h),
        CustomOutlinedButton(
          text: 'No, do this later',
          onPressed: () => pop(context),
        ),
      ],
    );
  }
}
