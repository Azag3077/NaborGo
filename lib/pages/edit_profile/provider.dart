import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../core/extensions/string.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../../utils/validators.dart';
import '../verify_otp/page.dart';

class _State {
  _State({
    this.isSecurePassword = true,
    this.text = '',
    this.password = '',
  });

  final bool isSecurePassword;
  final String text;
  final String password;

  _State copyWith({
    bool? isSecurePassword,
    String? text,
    String? password,
  }) {
    return _State(
      isSecurePassword: isSecurePassword ?? this.isSecurePassword,
      text: text ?? this.text,
      password: password ?? this.password,
    );
  }
}

class CustomerEditProfileNotifier extends StateNotifier<_State> {
  CustomerEditProfileNotifier(this._ref) : super(_State());
  final Ref _ref;

  void toggleOldPasswordTextVisibility() => 
      state = state.copyWith(isSecurePassword: !state.isSecurePassword);

  void updateText(String value) => state = state.copyWith(text: value);

  void updatePassword(String value) => state = state.copyWith(password: value);

  Future<void> onSave(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;
    final isEmail = state.text.isEmail;
    final normalizedText = isEmail
        ? state.text.trim()
        : Validator.normalizeNigerianPhone(state.text);

    if (!isEmail && normalizedText == null) {
      showSnackBar(
        'Enter a valid Nigerian phone number',
        SnackBarType.error,
      );
      return;
    }

    showSpinnerDialog(context, canPop: false);

    final response = await UserApiService.changeEmailOrPhoneNumber(
      text: normalizedText!,
      password: state.password,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    try {
      final user = await pushNamed(
        context,
        VerifyOtpPage.routeName,
        arguments: VerifyOtpPageArgs(
          provider: normalizedText,
          password: state.password,
          forNewUser: false,
          expirationSeconds: response.data ?? 60, // Use server value or default to 60s
        ),
      );

      if (!context.mounted) return;

      // Only show success and update if OTP was verified
      if (user is! UserProfile) return;

      final name = isEmail ? 'Email' : 'Phone number';
      
      // Update the user profile first
      _ref.read(userProfileProvider.notifier).state = user;
      
      // Then show success message
      showSnackBar(
        '$name change successfully',
        SnackBarType.success,
      );

      // Finally pop back
      pop(context);
    } catch (e) {
      if (!context.mounted) return;
      showSnackBar(
        'An error occurred while updating your profile.',
        SnackBarType.error,
      );
    }
  }
}

final editProfileNotifierProvider =
    StateNotifierProvider.autoDispose<CustomerEditProfileNotifier, _State>(
        (ref) => CustomerEditProfileNotifier(ref));
