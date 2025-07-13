import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../core/extensions/string.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/toast.dart';
import '../verify_otp/page.dart';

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

  // void onValidDocUpload(BuildContext context) =>
  //     pushNamed(context, AppRoutes.documentUpload.routeName);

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

    final response = await UserApiService.changeEmailOrPhoneNumber(
      text: _text,
      password: _password,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);

    final user = await pushNamed(
      context,
      VerifyOtpPage.routeName,
      arguments: VerifyOtpPageArgs(
        provider: _text,
        password: _password,
      ),
    );

    if (!context.mounted || user != UserProfile) return;
    final name = _text.isEmail ? 'Email' : 'Phone number';
    showToast('$name change successfully');

    _ref.read(userProfileProvider.notifier).state = user as UserProfile;
    pop(context);
  }
}

final editProfileNotifierProvider =
    StateNotifierProvider<CustomerEditProfileNotifier, _State>(
        (ref) => CustomerEditProfileNotifier(ref));
