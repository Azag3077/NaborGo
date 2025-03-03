import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/network/api_services/verification_codes.dart';
import '../../utils/toast.dart';

final verifyOtpPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.countdown = 0,
    this.code = '',
    this.isLoading = false,
  });

  final int countdown;
  final String code;
  final bool isLoading;

  _State copyWith({
    int? countdown,
    String? code,
    bool? isLoading,
  }) {
    return _State(
      countdown: countdown ?? this.countdown,
      code: code ?? this.code,
      isLoading: isLoading ?? this.isLoading,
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

  Future<void> onSendVerification(
    String provider,
    VerificationType verificationType,
  ) async {
    final response = await _verificationController.create(
      userName: provider,
      verificationType: verificationType,
    );

    // TODO: Implement shared error message info.
    if (response.data != true) return showToast(response.error!.message);
  }

  Future<void> onVerifyCode(
    BuildContext context,
    String provider,
    VoidCallback onComplete,
  ) async {
    state = state.copyWith(isLoading: true);

    final response = await _verificationController.validate(
      userName: provider,
      code: state.code,
    );

    if (!context.mounted) return;
    state = state.copyWith(isLoading: false);

    if (response.data != true) return showToast('Invalid code');

    _timer?.cancel();

    onComplete();
  }
}
