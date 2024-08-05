import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';

class _State {
  _State({
    this.countdown = 30,
    this.isLoading = false,
    this.hasError = false,
  });

  final int countdown;
  final bool isLoading;
  final bool hasError;

  _State copyWith({
    int? countdown,
    bool? isLoading,
    bool? hasError,
  }) {
    return _State(
      countdown: countdown ?? this.countdown,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
    );
  }
}

class OTPVerificationNotifier extends StateNotifier<_State> {
  OTPVerificationNotifier() : super(_State()) {
    startTimer();
  }

  Timer? _timer;

  void startTimer() {
    print('Azag');
    _timer?.cancel();
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _callback);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _callback(Timer timer) {
    if (state.countdown == 0) {
      timer.cancel();
    } else {
      state = state.copyWith(countdown: state.countdown - 1);
    }
  }

  void _stopTimer() => _timer?.cancel();

  void _resetTimer([int seconds = 30]) =>
      state = state.copyWith(countdown: seconds);

  void _stopAndResetTimer([int seconds = 30]) {
    _stopTimer();
    _resetTimer(seconds);
  }

  Future<void> onValidate(WidgetRef ref, String code, String routeName) async {
    state = state.copyWith(isLoading: true, hasError: false);

    await Future.delayed(const Duration(seconds: 2));
    state = state.copyWith(isLoading: false);

    if (code != '123456') {
      state = state.copyWith(hasError: true);
    } else if (ref.context.mounted) {
      _stopAndResetTimer();
      state = state.copyWith(countdown: 30);
      pushReplacementNamed(ref.context, routeName);
    }
  }

  void onResendCode() => _resetTimer();

  void onContactSupport(BuildContext context) {}
}

final otpVerificationNotifierProvider =
    StateNotifierProvider<OTPVerificationNotifier, _State>(
        (_) => OTPVerificationNotifier());
