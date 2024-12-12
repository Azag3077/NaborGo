import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/router.dart';
import '../../utils/providers.dart';
import '../../utils/toast.dart';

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
      isSecureConfirmNewPassword:
          isSecureConfirmNewPassword ?? this.isSecureConfirmNewPassword,
    );
  }
}

class ChangePasswordNotifier extends StateNotifier<_State> {
  ChangePasswordNotifier(this._ref) : super(_State());
  final StateNotifierProviderRef _ref;
  final formKey = GlobalKey<FormState>();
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

  void toggleOldPasswordTextVisibility() =>
      state = state.copyWith(isSecureOldPassword: !state.isSecureOldPassword);

  void toggleNewPasswordTextVisibility() =>
      state = state.copyWith(isSecureNewPassword: !state.isSecureNewPassword);

  void toggleConfirmPasswordTextVisibility() => state = state.copyWith(
      isSecureConfirmNewPassword: !state.isSecureConfirmNewPassword);

  Future<void> onChangePassword(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context, canPop: false);
    _handleChangePassword(context);
  }

  Future<void> _handleChangePassword(BuildContext context) async {
    final response = await UserApiService.changePassword(
      oldPassword: oldPasswordController.text.trim(),
      newPassword: newPasswordController.text.trim(),
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) showToast(response.error!.message);

    if (response.hasData) {
      return _handleSuccess(context, response.data!);
    }
  }

  void _handleSuccess(BuildContext context, UserProfile user) {
    _ref.read(userProfileProvider.notifier).state = user;

    showToast('Password change successfully');
    pop(context);
  }
}

final changePasswordNotifierProvider =
    StateNotifierProvider.autoDispose<ChangePasswordNotifier, _State>(
        (ref) => ChangePasswordNotifier(ref));
