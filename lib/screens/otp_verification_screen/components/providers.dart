import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class TimerNotifier extends StateNotifier<int> {
  TimerNotifier() : super(30) {
    startTimer();
  }

  Timer? _timer;

  void startTimer() {
    _timer?.cancel();
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _callback);
  }

  void _callback(Timer timer) {
    if (state == 0) {
      timer.cancel();
    } else {
      state--;
    }
  }

  void stopTimer() => _timer?.cancel();

  void resetTimer([int seconds = 30]) {
    state = seconds;
    startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final timerProvider =
    StateNotifierProvider<TimerNotifier, int>((ref) => TimerNotifier());

final isLoadingProvider = StateProvider<bool>((ref) => false);
final hasErrorProvider = StateProvider<bool>((ref) => false);
