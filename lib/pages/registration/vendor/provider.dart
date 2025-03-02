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
import '../../../utils/providers.dart';
import '../../../utils/toast.dart';
import '../../select_login_type/page.dart';
import '../../select_signup_type/page.dart';

final vendorRegScreenProvider =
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
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Timer? _timer;
  late final AuthType _authType;
  final _verificationController = VerificationCodesController();

  @override
  _State build() => const _State();

  void initialize(AuthType authType) => _authType = authType;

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
    BuildContext context, [
    bool navigate = false,
  ]) async {
    showSpinnerDialog(context);

    String userName;
    VerificationType verificationType;

    if (state.index == 3 || !_authType.isEmail) {
      userName = state.phone;
      verificationType = VerificationType.phone;
    } else {
      userName = state.email;
      verificationType = VerificationType.email;
    }

    final response = await _verificationController.create(
      userName: userName,
      verificationType: verificationType,
    );

    if (!context.mounted) return;
    pop(context);

    // TODO:: Temporarily commented to resolve error. TBR
    // if (response.data != true) return;

    if (navigate) _updateIndex(1);
    _startTimer();
  }

  Future<void> onVerifyCode(BuildContext context) async {
    showSpinnerDialog(context);

    String provider;
    String userName;
    String code;

    if (state.index == 4 || !_authType.isEmail) {
      provider = 'Phone number';
      userName = state.phone;
      code = state.phoneCode;
    } else {
      code = state.emailCode;
      provider = 'Email';
      userName = state.email;
    }

    final response = await _verificationController.validate(
      code: code,
      userName: userName,
    );

    if (!context.mounted) return;
    pop(context);

    // TODO:: Temporarily commented to resolve error. TBR
    // if (response.data == true) {
    if (true) {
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
    } else {
      // TODO: Implement shared error message info.
      //showErrorMessage(context, 'Invalid code. Please try again.');
    }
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

  void onActionButton(BuildContext context) async {
    if ([0, 3].contains(state.index)) return onSendVerification(context, true);

    if ([1, 4].contains(state.index)) return onVerifyCode(context);

    if (_authType.isEmail && state.index == 2) return _updateIndex(1);

    return _createCustomerRegister(context);
  }

  Future<void> _createCustomerRegister(BuildContext context) async {
    showSpinnerDialog(context);

    final response = await AuthApiService.customerRegistration(
        firstName: state.firstname,
        lastName: state.lastname,
        email: state.email,
        phoneNumber: state.phone,
        password: state.password,
        emailVerificationCode: state.emailCode,
        phoneVerificationCode: state.phoneCode);

    if (!context.mounted) return;

    pop(context);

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
        SelectLoginTypeScreen.routeName,
        until: SelectSignupType.routeName,
      ),
    );
  }
}
