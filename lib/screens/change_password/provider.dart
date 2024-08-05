
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State({
    this.isSecureOldPassword = true,
    this.isSecureNewPassword = true,
    this.isSecureConfirmNewPassword = true,
  });
  final bool isSecureOldPassword;
  final bool isSecureNewPassword;
  final bool isSecureConfirmNewPassword;
  _State copyWith({
    bool? isSecureOldPassword,
    bool? isSecureNewPassword,
    bool? isSecureConfirmNewPassword,
  }) {
    return _State(
      isSecureOldPassword: isSecureOldPassword ?? this.isSecureOldPassword,
      isSecureNewPassword: isSecureNewPassword ?? this.isSecureNewPassword,
      isSecureConfirmNewPassword: isSecureConfirmNewPassword ?? this.isSecureConfirmNewPassword,
    );
  }
}

class ChangePasswordNotifier extends StateNotifier<_State> {
  ChangePasswordNotifier() : super(_State());
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmNewPasswordController = TextEditingController();

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmNewPasswordController.dispose();
    super.dispose();
  }

  void toggleOldPasswordTextVisibility() => state = state.copyWith(isSecureOldPassword: !state.isSecureOldPassword);

  void toggleNewPasswordTextVisibility() => state = state.copyWith(isSecureNewPassword: !state.isSecureNewPassword);

  void toggleConfirmPasswordTextVisibility() => state = state.copyWith(isSecureConfirmNewPassword: !state.isSecureConfirmNewPassword);
}

final changePasswordNotifierProvider =
StateNotifierProvider<ChangePasswordNotifier, _State>(
        (_) => ChangePasswordNotifier());