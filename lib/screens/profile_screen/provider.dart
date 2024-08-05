import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../otp_verification_screen/screen.dart';
import 'components/bottom_sheet.dart';

class _State {
  _State({
    this.bioSignIn = false,
    this.pushNotification = true,
  });

  final bool bioSignIn;
  final bool pushNotification;

  _State copyWith({
    bool? bioSignIn,
    bool? pushNotification,
  }) {
    return _State(
      bioSignIn: bioSignIn ?? this.bioSignIn,
      pushNotification: pushNotification ?? this.pushNotification,
    );
  }
}

class ProfileNotifier extends StateNotifier<_State> {
  ProfileNotifier() : super(_State());

  void toggleBioSignInSwitch() =>
      state = state.copyWith(bioSignIn: !state.bioSignIn);

  void togglePushNotificationSwitch() =>
      state = state.copyWith(pushNotification: !state.pushNotification);

  void onEditProfile(BuildContext context) {}

  void onChangePassword(BuildContext context) {
    pushNamed(
      context,
      AppRoutes.otpVerification.routeName,
      arguments: OtpVerificationArgs(
        phoneNumber: '01234567891',
        routeName: AppRoutes.changePassword.routeName,
      ),
    );
  }

  void onContactSupport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return ContactBottomSheet(
          onInAppCall: () {},
          onDialNumber: () => {},
        );
      },
    );
  }

  void onAbout(BuildContext context) {}

  void onLogout(BuildContext context) {
    pushNamedAndRemoveUntil(context, AppRoutes.login.routeName);
  }

  void onViewLicense(BuildContext context) {}
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, _State>((_) => ProfileNotifier());
