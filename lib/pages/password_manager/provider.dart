import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../data/models/user.dart';
import '../../data/network/api_response.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/app_routes.dart';
import '../../routers/router.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../reset_password/page.dart';

class _State {
  _State({
    this.isSecureOldPassword = true,
    this.isSecureNewPassword = true,
    this.password = '',
    this.password1 = '',
    this.password2 = '',
  });

  final bool isSecureOldPassword;
  final bool isSecureNewPassword;
  final String password;
  final String password1;
  final String password2;

  _State copyWith({
    bool? isSecureOldPassword,
    bool? isSecureNewPassword,
    String? password,
    String? password1,
    String? password2,
  }) {
    return _State(
      password: password ?? this.password,
      password1: password1 ?? this.password1,
      password2: password2 ?? this.password2,
      isSecureOldPassword: isSecureOldPassword ?? this.isSecureOldPassword,
      isSecureNewPassword: isSecureNewPassword ?? this.isSecureNewPassword,
    );
  }
}

class _Notifier extends StateNotifier<_State> {
  _Notifier(this._ref) : super(_State());
  final Ref _ref;

  void toggleOldPasswordTextVisibility() =>
      state = state.copyWith(isSecureOldPassword: !state.isSecureOldPassword);

  void toggleNewPasswordTextVisibility() =>
      state = state.copyWith(isSecureNewPassword: !state.isSecureNewPassword);

  Future<void> onSave(
    BuildContext context,
    GlobalKey<FormState> formKey,
    String? email,
    String? code,
  ) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context, canPop: false);

    late final ApiResponse<UserProfile> response;

    if (email == null) {
      response = await UserApiService.changePassword(
        oldPassword: state.password,
        newPassword: state.password1,
      );
    } else {
      response = await UserApiService.resetPassword(
        email: email,
        emailVerificationCode: code!,
        newPassword: state.password1,
      );
    }

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return;
    }

    if (response.hasData) {
      _handleSuccess(context, response.data!, email != null);
    }
  }

  void _handleSuccess(
    BuildContext context,
    UserProfile user,
    bool isReset,
  ) {
    _ref.read(userProfileProvider.notifier).state = user;

    showSnackBar(
      'Password changed successfully',
      SnackBarType.success,
    );

    if (isReset) {
      // For password reset, navigate to main app and clear the stack
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.navigation.routeName,
        (route) => false,
      );
    } else {
      // For password change, just pop back to previous screen
      pop(context);
    }
  }

  void onForgotPassword(BuildContext context) =>
      pushNamed(context, ResetPasswordScreen.routeName);

  void updatePassword(String value) =>
      state = state.copyWith(password: value.trim());

  void updateNewPassword(String value) =>
      state = state.copyWith(password1: value.trim());

  void updateConfirmNewPassword(String value) =>
      state = state.copyWith(password2: value.trim());
}

final passwordManagerNotifierProvider =
    StateNotifierProvider.autoDispose<_Notifier, _State>(
        (ref) => _Notifier(ref));
