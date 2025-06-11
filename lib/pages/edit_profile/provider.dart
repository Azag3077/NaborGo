import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/app_routes.dart';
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

class CustomerEditProfileNotifier extends StateNotifier<_State> {
  CustomerEditProfileNotifier(this._ref) : super(_State());
  final Ref _ref;
  String _text = '';
  String _password = '';

  void onEditProfile(BuildContext context) =>
      pushNamed(context, AppRoutes.bankAccountDetails.routeName);

  void onMyService(BuildContext context) =>
      pushNamed(context, AppRoutes.myServices.routeName);

  void onBankAccountDetails(BuildContext context) =>
      pushNamed(context, AppRoutes.bankAccountDetails.routeName);

  void onValidDocUpload(BuildContext context) =>
      pushNamed(context, AppRoutes.documentUpload.routeName);

  void toggleOldPasswordTextVisibility() =>
      state = state.copyWith(isSecureOldPassword: !state.isSecureOldPassword);

  void updateText(String value) => _text = value;
  void updatePassword(String value) => _password = value;

  Future<void> onSave(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context, canPop: false);
    _handleChangePassword(context);
  }

  Future<void> _handleChangePassword(BuildContext context) async {
    final response = await UserApiService.changeEmailOrPhoneNumber(
      text: _text,
      password: _password,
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

final editProfileNotifierProvider =
    StateNotifierProvider<CustomerEditProfileNotifier, _State>(
        (ref) => CustomerEditProfileNotifier(ref));
