import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/enums.dart';
import '../../data/network/api_services/verification_codes.dart';
import '../../data/network/dio_client.dart';
import '../../routers/router.dart';

final registrationScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.index = 0,
    this.countdown = 0,
    this.firstname = '',
    this.lastname = '',
    this.email = '',
    this.code = '',
    this.phone = '',
    this.password = '',
    this.obscurePassword = true,
  });

  final int index;
  final int countdown;
  final String firstname;
  final String lastname;
  final String email;
  final String code;
  final String phone;
  final String password;
  final bool obscurePassword;

  _State copyWith({
    int? index,
    int? countdown,
    String? firstname,
    String? lastname,
    String? email,
    String? code,
    String? phone,
    String? password,
    bool? obscurePassword,
  }) {
    return _State(
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      index: index ?? this.index,
      countdown: countdown ?? this.countdown,
      email: email ?? this.email,
      code: code ?? this.code,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Timer? _timer;
  late final bool _cond;
  late final VerificationCodesController _verificationController;

  _Notifier() {
    _verificationController = VerificationCodesController();
  }

  @override
  _State build() => const _State();

  void initialize(bool cond) => _cond = cond;

  void onFirstnameChanged(String value) =>
      state = state.copyWith(firstname: value);

  void onLastnameChanged(String value) =>
      state = state.copyWith(lastname: value);

  void onEmailChanged(String value) => state = state.copyWith(email: value);

  void onCodeChanged(String value) => state = state.copyWith(code: value);

  void onPhoneChanged(String value) => state = state.copyWith(phone: value);

  void onPassChanged(String value) => state = state.copyWith(password: value);

  void toggleObscurePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void onPageChanged(int index) =>
      state = state.copyWith(index: max(0, state.index + index));

  Future<void> onCodeCompleted(BuildContext context, VerificationType verificationType) async {
    showSpinnerDialog(context);

    final response = await _verificationController.validate(
      code: state.code,
      userName: verificationType == VerificationType.email ? state.email : state.phone,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.data == true) {
      showSuccessDialog(
        context: context,
        image: ImageAssetNames.successfulVerification,
        title: 'Congratulations',
        subtitle: '${verificationType == VerificationType.email ? 'Email' : 'Phone number'} successfully verified',
        buttonText: 'Next',
        buttonCallback: () {
          pop(context);
          onPageChanged(1);
        },
      );
    } else {
      // TODO: Implement shared error message info.
      //showErrorMessage(context, 'Invalid code. Please try again.');
    }
  }

  Future<void> onSend(BuildContext context, VerificationType verificationType) async {
    showSpinnerDialog(context);

    final response = await _verificationController.create(
      userName: verificationType == VerificationType.email ? state.email : state.phone,
      verificationType: verificationType,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.data == true) {
      _startTimer();
    }
  }

  void onSkip(BuildContext context) => onPageChanged(1);

  void _startTimer() {
    _timer?.cancel();
    state = state.copyWith(countdown: 30); // Reset
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _callback);
  }

  void _callback(Timer timer) {
    if (state.countdown == 0) return timer.cancel();

    state = state.copyWith(countdown: state.countdown - 1);
  }
  
  Future<void> onActionButton(BuildContext context) async {
    if (!context.mounted) return;

    if (_cond) {
      switch (state.index) {
        case 0: // Email Entry
          await onSend(context, VerificationType.email);
          break;
        case 1: // Email Verification
          return onCodeCompleted(context, VerificationType.email);
        case 2: // Name Entry - Just move to next step
          break;
        case 3: // Phone Entry
          await onSend(context, VerificationType.phone);
          break;
        case 4: // Phone Verification
          return onCodeCompleted(context, VerificationType.phone);
      }
    } else {
      switch (state.index) {
        case 0: // Phone Entry (first step)
          await onSend(context, VerificationType.phone);
          break;
        case 1: // Phone Verification
          return onCodeCompleted(context, VerificationType.phone);
      }
    }

    onPageChanged(1); // Move to the next step
  }
}