import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../constants/text_constants.dart';
import '../../routers/app_routes.dart';
import '../../services/service.dart';
import '../../utils/dail_contact.dart';
import '../otp_verification_screen/screen.dart';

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

class ProfileNotifier extends StateNotifier<_State> {
  ProfileNotifier() : super(_State());

  void toggleAvailabilityStatus() =>
      state = state.copyWith(availabilityStatus: !state.availabilityStatus);

  void toggleBioSignInSwitch() =>
      state = state.copyWith(bioSignIn: !state.bioSignIn);

  void togglePushNotificationSwitch() =>
      state = state.copyWith(pushNotification: !state.pushNotification);

  void onEditProfile(BuildContext context) => pushNamed(
        context,
        AppRoutes.editProfile.routeName,
        arguments: Work4MeText.editProfile,
      );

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

  void onLogout(BuildContext context) {
    ApiServices.user.updateCoordinates(latitude: 0, longitude: 0);
    // pushNamedAndRemoveUntil(context, AppRoutes.login.routeName);
  }

  void onViewLicense(BuildContext context) {}
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, _State>((_) => ProfileNotifier());
