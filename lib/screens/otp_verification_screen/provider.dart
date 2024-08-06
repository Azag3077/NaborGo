import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import 'screen.dart';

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
  OTPVerificationNotifier(this._ref, this._pageArgs) : super(_State()) {
    _initState();
  }

  final StateNotifierProviderRef _ref;
  final OtpVerificationArgs _pageArgs;

  Timer? _timer;
  bool _completed = false;

  void _initState() {
    _onStart();
    _ref.onResume(_onResume);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onStart() {
    _sendOtpToUser();
    _startTimer();
  }

  void _sendOtpToUser() {
    debugPrint('Sending OTP to: ${_pageArgs.phoneNumber}');
  }

  void _startTimer() {
    debugPrint('Timer started..');
    _timer?.cancel(); // Stop timer even it not counting
    state = state.copyWith(countdown: 30); // Reset
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _callback);
  }

  void _onResume() {
    debugPrint('Page resumed');
    if (_completed) {
      _completed = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onStart();
      });
    }
  }

  void _callback(Timer timer) {
    if (state.countdown == 0) {
      timer.cancel();
    } else {
      state = state.copyWith(countdown: state.countdown - 1);
    }
  }

  Future<void> onValidate(BuildContext context, String code) async {
    state = state.copyWith(isLoading: true, hasError: false);

    await Future.delayed(const Duration(seconds: 2));
    state = state.copyWith(isLoading: false);

    if (code != '123456') {
      state = state.copyWith(hasError: true);
    } else if (context.mounted) {
      _completed = true;
      pushReplacementNamed(context, _pageArgs.routeName);
    }
  }

  void onResendCode() => _startTimer();

  void onContactSupport(BuildContext context) {}
}

final otpVerificationNotifierProvider = StateNotifierProvider.family<
        OTPVerificationNotifier, _State, OtpVerificationArgs>(
    (ref, pageArgs) => OTPVerificationNotifier(ref, pageArgs));
