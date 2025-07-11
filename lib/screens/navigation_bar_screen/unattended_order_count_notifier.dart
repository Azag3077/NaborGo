import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A notifier that manages the unattended order count.
class UnattendedOrderCountNotifier extends AutoDisposeNotifier<int> {
  @override
  int build() {
    return 0;
  }

  void increment() => state++;

  void reset() => state = 0;

  void setCount(int count) => state = count;
}

final unattendedOrderCountProvider =
    AutoDisposeNotifierProvider<UnattendedOrderCountNotifier, int>(
        UnattendedOrderCountNotifier.new);
