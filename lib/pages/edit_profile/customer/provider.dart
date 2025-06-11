import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../constants/asset_path.dart';
import '../../../data/enums.dart';
import '../../../data/models/user.dart';
import '../../../data/network/api_services/auth.dart';
import '../../../data/network/api_services/verification_codes.dart';
import '../../../routers/router.dart';
import '../../../utils/enums.dart';
import '../../../utils/providers.dart';
import '../../../utils/toast.dart';
import '../../select_login_type/page.dart';
import '../../select_signup_type/page.dart';

final customerRegScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.index = 0,
    this.popIndex = 0,
    this.countdown = 0,
    this.firstname = '',
    this.lastname = '',
    this.email = '',
    this.phoneCode = '',
    this.emailCode = '',
    this.phone = '',
    this.password = '',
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
  final String password;
  final bool obscurePassword;
  final bool isLoading;

  _State copyWith({
    int? index,
    int? popIndex,
    int? countdown,
    String? firstname,
    String? lastname,
    String? email,
    String? phoneCode,
    String? emailCode,
    String? phone,
    String? password,
    bool? obscurePassword,
    bool? isLoading,
  }) {
    return _State(
      index: index ?? this.index,
      popIndex: popIndex ?? this.popIndex,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      countdown: countdown ?? this.countdown,
      email: email ?? this.email,
      phoneCode: phoneCode ?? this.phoneCode,
      emailCode: emailCode ?? this.emailCode,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Timer? _timer;
  final _verificationController = VerificationCodesController();

  @override
  _State build() => const _State();

  void onFirstnameChanged(String value) =>
      state = state.copyWith(firstname: value.trim());

  void onLastnameChanged(String value) =>
      state = state.copyWith(lastname: value.trim());

  void onEmailChanged(String value) =>
      state = state.copyWith(email: value.trim());

  void onEmailCodeChanged(String value) =>
      state = state.copyWith(emailCode: value.trim());

  void onPhoneCodeChanged(String value) =>
      state = state.copyWith(phoneCode: value.trim());

  void onPhoneChanged(String value) =>
      state = state.copyWith(phone: value.trim());

  void onPassChanged(String value) =>
      state = state.copyWith(password: value.trim());

  void toggleObscurePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void onPopInvokedWithResult(_, __) {
    if (state.index > state.popIndex) _updateIndex(-1);
  }

  void _updateIndex(int value) =>
      state = state.copyWith(index: state.index + value);

  Future<void> onSendVerification(
    BuildContext context,
    VerificationType verificationType, [
    bool navigate = false,
  ]) async {
    state = state.copyWith(isLoading: true);

    final response = await _verificationController.create(
      userName: verificationType.isEmail ? state.email : state.phone,
      verificationType: verificationType,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    // TODO: Implement shared error message info.
    if (response.data != true) return showToast(response.error!.message);

    if (navigate) _updateIndex(1);
    _startTimer();
  }

  Future<void> onVerifyCode(
    BuildContext context,
    VerificationType verificationType,
  ) async {
    state = state.copyWith(isLoading: true);
    late final String username;
    late final String code;

    if (verificationType.isEmail) {
      code = state.emailCode;
      username = state.email;
    } else {
      username = state.phone;
      code = state.phoneCode;
    }

    final response = await _verificationController.validate(
      code: code,
      userName: username,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.data != true) return showToast('Invalid code');

    _timer?.cancel();
    if (verificationType.isEmail) {
      onEmailCodeChanged('');
    } else {
      onPhoneCodeChanged('');
    }
    state = state.copyWith(popIndex: state.index + 1);

    showSuccessDialog(
      context: context,
      image: ImageAssetNames.successfulVerification,
      title: 'Congratulations',
      subtitle:
          '${verificationType.name[0].toUpperCase()}${verificationType.name.substring(1)} successfully verified',
      buttonText: 'Next',
      buttonCallback: () {
        pop(context);
        _updateIndex(1);
      },
    );
  }

  void onSkip(BuildContext context) {
    onPhoneCodeChanged('');
    _updateIndex(1);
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
      password: state.password,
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
          'getting your needed service provider.',
      buttonText: 'Log In',
      buttonCallback: () => pushNamedAndRemoveUntil(
        context,
        SelectLoginTypeScreen.routeName,
        until: SelectSignupType.routeName,
      ),
    );
  }
}
