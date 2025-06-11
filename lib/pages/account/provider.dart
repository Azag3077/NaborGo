import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/providers.dart';
import '../../constants/text_constants.dart';
import '../../data/network/api_services/user.dart';
import '../../pages/select_login_type/page.dart';
import '../../routers/app_routes.dart';
import '../contact_support/page.dart';
import '../edit_profile/page.dart';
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

  void onContactSupport(BuildContext context) =>
      pushNamed(context, ContactSupportPage.routeName);

  void onAbout(BuildContext context) {}

  void onEditPhone(BuildContext context) =>
      pushNamed(context, EditProfileScreen.routeName, arguments: true);

  void onEditEmail(BuildContext context) =>
      pushNamed(context, EditProfileScreen.routeName, arguments: false);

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
