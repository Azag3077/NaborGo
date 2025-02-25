import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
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

  void onCodeCompleted(BuildContext context) async {
    showSpinnerDialog(context);

    await Future.delayed(const Duration(seconds: 2));
    if (!context.mounted) return;

    pop(context);

    if (state.code == '1234') {
      showSuccessDialog(
        context: context,
        image: ImageAssetNames.successfulVerification,
        title: 'Congratulations',
        subtitle: '${_cond ? 'Email' : 'Phone number'} successfully verified',
        buttonText: 'Next',
        buttonCallback: () {
          pop(context);
          onPageChanged(1);
        },
      );
    }
  }

  Future<void> onResend(BuildContext context) async {
    showSpinnerDialog(context);
    await Future.delayed(const Duration(seconds: 2));

    if (!context.mounted) return;
    pop(context);

    _startTimer();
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
    if ([0, 3].contains(state.index)) {
      await onResend(context);
      if (!context.mounted) return;
    }

    if ([1, 4].contains(state.index)) return onCodeCompleted(context);

    onPageChanged(1);
  }
}
