import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/network/api_response.dart';
import '../../data/network/api_services/user.dart';
import '../../data/network/api_services/verification_codes.dart';
import '../../routers/app_routes.dart';
import '../../utils/snack_bar.dart';

final verifyOtpPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.countdown = 0,
    this.code = '',
    this.isLoading = false,
    this.isResending = false,
  });

  final int countdown;
  final String code;
  final bool isLoading;
  final bool isResending;

  _State copyWith({
    int? countdown,
    String? code,
    bool? isLoading,
    bool? isResending,
  }) {
    return _State(
      countdown: countdown ?? this.countdown,
      code: code ?? this.code,
      isLoading: isLoading ?? this.isLoading,
      isResending: isResending ?? this.isResending,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Timer? _timer;
  final _verificationController = VerificationCodesController();

  @override
  _State build() {
    Future.delayed(const Duration(milliseconds: 100), startTimer);
    return const _State();
  }

  void onChanged(String value) => state = state.copyWith(code: value);

  void startTimer() {
    _timer?.cancel();
    state = state.copyWith(countdown: 30);
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _timerCallback);
  }

  void _timerCallback(Timer timer) {
    if (state.countdown == 0) return timer.cancel();

    state = state.copyWith(countdown: state.countdown - 1);
  }

  Future<bool> onSendVerification(
      String provider, bool isEmail, bool forNewUser,
      [String? password]) async {
    state = state.copyWith(isResending: true);

    late final ApiResponse response;
    if (password == null) {
      response = await _verificationController.create(
          userName: provider, isEmail: isEmail, forNewUser: forNewUser);
    } else {
      response = await UserApiService.changeEmailOrPhoneNumber(
        text: provider,
        password: password,
      );
    }

    state = state.copyWith(isResending: false);

    // TODO: Implement shared error message info.
    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );

      return false;
    }

    startTimer();
    return true;
  }

  Future<void> onVerifyCode(
    BuildContext context,
    String provider,
    String? password,
    bool forNewUser,
    ValueChanged<String>? onComplete,
  ) async {
    state = state.copyWith(isLoading: true);

    try {
      late final ApiResponse response;
      if (password == null) {
        response = await _verificationController.validate(
            userName: provider, code: state.code, forNewUser: forNewUser);
      } else {
        response = await UserApiService.verifyEmailOrPhoneNumber(
          text: provider,
          code: state.code,
        );
      }

      if (!context.mounted) {
        state = state.copyWith(isLoading: false);
        return;
      }
      
      state = state.copyWith(isLoading: false);

      if (response.hasError) {
        return showSnackBar(
          response.error!.message,
          SnackBarType.error,
        );
      }

      if (response.data == null) {
        return showSnackBar(
          'Invalid verification code.',
          SnackBarType.error,
        );
      }

      _timer?.cancel();

      if (onComplete == null) {
        // Pop with the user data (UserProfile for email/phone change, or bool for registration)
        pop(context, response.data);
      } else {
        onComplete(state.code);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      showSnackBar(
        'An error occurred. Please try again.',
        SnackBarType.error,
      );
    }
  }
}
