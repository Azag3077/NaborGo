import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/enums.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/api_services/verification_codes.dart';
import '../../routers/router.dart';
import '../../utils/enums.dart';
import '../../utils/providers.dart';
import '../../utils/toast.dart';
import '../login/page.dart';
import '../select_signup_type/page.dart';

class BaseRegState {
  const BaseRegState({
    this.index = 0,
    this.popIndex = 0,
    this.countdown = 0,
    this.firstname = '',
    this.lastname = '',
    this.email = '',
    this.phoneCode = '',
    this.emailCode = '',
    this.phone = '',
    this.password1 = '',
    this.password2 = '',
    this.obscurePassword = true,
    this.isLoading = false,
  });

  final int index;
  final int popIndex;
  final int countdown;
  final String firstname;
  final String lastname;
  final String email;
  final String phoneCode;
  final String emailCode;
  final String phone;
  final String password1;
  final String password2;
  final bool obscurePassword;
  final bool isLoading;

  BaseRegState copyWith({
    int? index,
    int? popIndex,
    int? countdown,
    String? firstname,
    String? lastname,
    String? email,
    String? phoneCode,
    String? emailCode,
    String? phone,
    String? password1,
    String? password2,
    bool? obscurePassword,
    bool? isLoading,
  }) {
    return BaseRegState(
      index: index ?? this.index,
      popIndex: popIndex ?? this.popIndex,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      countdown: countdown ?? this.countdown,
      email: email ?? this.email,
      phoneCode: phoneCode ?? this.phoneCode,
      emailCode: emailCode ?? this.emailCode,
      phone: phone ?? this.phone,
      password1: password1 ?? this.password1,
      password2: password2 ?? this.password2,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

abstract class BaseRegNotifier extends AutoDisposeNotifier<BaseRegState> {
  Timer? _timer;
  final _verificationController = VerificationCodesController();

  @override
  BaseRegState build();

  void onEmailChanged(String text) =>
      state = state.copyWith(email: text.trim());

  void onPassword1Changed(String text) =>
      state = state.copyWith(password1: text.trim());

  void onPassword2Changed(String text) =>
      state = state.copyWith(password2: text.trim());

  void togglePasswordVisibility() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void onEmailCodeChanged(String text) =>
      state = state.copyWith(emailCode: text);

  void onPhoneCodeChanged(String value) =>
      state = state.copyWith(phoneCode: value.trim());

  void _updateIndex(int value) =>
      state = state.copyWith(index: state.index + value);

  Future<void> onVerifyCode(
    BuildContext context,
    VerificationType verType,
  ) async {
    state = state.copyWith(isLoading: true);

    late final String provider;
    late final String username;
    late final String code;

    if (verType.isEmail) {
      code = state.emailCode;
      provider = 'Email';
      username = state.email;
    } else {
      provider = 'Phone number';
      username = state.phone;
      code = state.phoneCode;
    }

    final response = await _verificationController.validate(
      userName: username,
      code: code,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.data != true) return showToast('Invalid code');

    _timer?.cancel();
    onPhoneCodeChanged('');
    state = state.copyWith(popIndex: state.index + 1);

    showSuccessDialog(
      context: context,
      image: ImageAssetNames.successfulVerification,
      title: 'Congratulations',
      subtitle: '$provider successfully verified',
      buttonText: 'Next',
      buttonCallback: () {
        pop(context);
        _updateIndex(1);
      },
    );
  }

  Future<void> onSendVerification(
    BuildContext context,
    VerificationType verType, [
    bool navigate = false,
  ]) async {
    state = state.copyWith(isLoading: true);

    final response = await _verificationController.create(
      userName: verType.isEmail ? state.email : state.phone,
      verificationType: verType,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.data != true) return showToast(response.error!.message);

    if (navigate) _updateIndex(1);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    state = state.copyWith(countdown: 30);
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _timerCallback);
  }

  void _timerCallback(Timer timer) {
    if (state.countdown == 0) return timer.cancel();

    state = state.copyWith(countdown: state.countdown - 1);
  }
}

final customerRegPageProvider =
    AutoDisposeNotifierProvider<_Notifier, BaseRegState>(_Notifier.new);

class _Notifier extends BaseRegNotifier {
  @override
  BaseRegState build() => const BaseRegState();

  void onActionButton(
    BuildContext context,
    CustomerRegistrationScreenStep screen,
    AuthType authType,
    String? token,
  ) async {
    switch (screen) {
      case CustomerRegistrationScreenStep.emailInput:
      case CustomerRegistrationScreenStep.phoneInput:
        final verificationType = _getVerificationType(screen);
        return onSendVerification(context, verificationType, true);

      case CustomerRegistrationScreenStep.emailVerification:
      case CustomerRegistrationScreenStep.phoneVerification:
        final verificationType = _getVerificationType(screen);
        return onVerifyCode(context, verificationType);

      case CustomerRegistrationScreenStep.basicDetails:
        return _updateIndex(1);
      default:
        return _createCustomerRegister(context, authType, token);
    }
  }

  VerificationType _getVerificationType(
      CustomerRegistrationScreenStep screenStep) {
    return screenStep == CustomerRegistrationScreenStep.emailInput
        ? VerificationType.email
        : VerificationType.phone;
  }

  Future<void> _createCustomerRegister(
    BuildContext context,
    AuthType authType,
    String? token,
  ) async {
    state = state.copyWith(isLoading: true);

    final response = await AuthApiService.customerRegistration(
      firstName: state.firstname,
      lastName: state.lastname,
      email: state.email,
      phoneNumber: state.phone,
      password: state.password1,
      emailVerificationCode: state.emailCode,
      phoneVerificationCode: state.phoneCode,
      provider: authType.name,
      token: token,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) {
      return showToast(response.error!.message);
    }

    if (response.hasData) {
      return _handleSuccess(context, response.data!);
    }
  }

  void _handleSuccess(BuildContext context, UserProfile data) {
    ref.read(userProfileProvider.notifier).state = data;
    showSuccessDialog(
      context: context,
      image: ImageAssetNames.circleCheckmark,
      title: 'Your account was successfully created!',
      subtitle: 'Only one click to explore '
          'getting yor needed service provider.',
      buttonText: 'Log In',
      buttonCallback: () => pushNamedAndRemoveUntil(
        context,
        LoginScreen.routeName,
        until: SelectSignupType.routeName,
      ),
    );
  }
}
