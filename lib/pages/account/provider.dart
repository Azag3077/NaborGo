import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/providers.dart';
import '../../components/bottom_sheet_layout.dart';
import '../../constants/text_constants.dart';
import '../../data/network/api_services/user.dart';
import '../../pages/select_login_type/page.dart';
import '../../routers/app_routes.dart';
import '../../utils/dail_contact.dart';
import '../password_manager/page.dart';
import '../profile/page.dart';
import 'components/dialog.dart';

class _State {
  _State({
    this.availabilityStatus = false,
    this.bioSignIn = false,
    this.pushNotification = true,
  });

  final bool availabilityStatus;
  final bool bioSignIn;
  final bool pushNotification;

  _State copyWith({
    bool? availabilityStatus,
    bool? bioSignIn,
    bool? pushNotification,
  }) {
    return _State(
      bioSignIn: bioSignIn ?? this.bioSignIn,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      pushNotification: pushNotification ?? this.pushNotification,
    );
  }
}

class _ProfileNotifier extends Notifier<_State> {
  @override
  _State build() => _State();

  void toggleAvailabilityStatus(BuildContext context) {
    if (isGuestUser(context)) return;
    state = state.copyWith(availabilityStatus: !state.availabilityStatus);
  }

  void toggleBioSignInSwitch(BuildContext context) {
    if (isGuestUser(context)) return;
    state = state.copyWith(bioSignIn: !state.bioSignIn);
  }

  void togglePushNotificationSwitch(BuildContext context) {
    if (isGuestUser(context)) return;
    state = state.copyWith(pushNotification: !state.pushNotification);
  }

  void onEditProfile(BuildContext context) {
    if (isGuestUser(context)) return;

    pushNamed(
      context,
      ProfileScreen.routeName,
      arguments: Work4MeText.editProfile,
    );
  }

  bool isGuestUser(BuildContext context) {
    if (ref.read(userProfileProvider)!.isGuest) {
      showAdaptiveDialog(
        context: context,
        builder: (_) => const GuestSigninDialog(),
      );
      return true;
    }

    return false;
  }

  void onChangePassword(BuildContext context) {
    if (isGuestUser(context)) return;

    pushNamed(context, PasswordManager.routeName);
  }

  void onContactSupport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: Work4MeText.contactSupport1,
          pryButtonText: Work4MeText.inAppChat,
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

  void onAbout(BuildContext context) {}

  Future<void> onLogout(BuildContext context) async {
    final result = await showModalBottomSheet<bool?>(
      context: context,
      builder: (_) => const LogoutBottomSheetContent(),
    );

    if (!context.mounted || result != true) return;

    pushNamedAndRemoveUntil(context, SelectLoginTypeScreen.routeName);
    UserApiService.logout();
  }

  void onViewLicense(BuildContext context) {}
}

final profileNotifierProvider =
    NotifierProvider<_ProfileNotifier, _State>(_ProfileNotifier.new);
