import 'package:flutter_riverpod/flutter_riverpod.dart';

class UnattendedOrderState {
  final int count;
  final Set<String> unseenOrderIds;

  UnattendedOrderState({required this.count, required this.unseenOrderIds});

  UnattendedOrderState copyWith({
    int? count,
    Set<String>? unseenOrderIds,
  }) {
    return UnattendedOrderState(
      count: count ?? this.count,
      unseenOrderIds: unseenOrderIds ?? this.unseenOrderIds,
    );
  }
}

class UnattendedOrderCountNotifier extends StateNotifier<UnattendedOrderState> {
  UnattendedOrderCountNotifier() : super(UnattendedOrderState(count: 0, unseenOrderIds: {}));

  void increment(String orderId) {
    if (state.unseenOrderIds.contains(orderId)) return; // duplicates prevented so count doesn't increase
    // when multiple count notifications are sent for same orderId.
    final updatedSet = {...state.unseenOrderIds, orderId};
    state = state.copyWith(count: updatedSet.length, unseenOrderIds: updatedSet);
  }

  void markAsSeen(String orderId) {
    if (!state.unseenOrderIds.contains(orderId)) return;
    final updatedSet = {...state.unseenOrderIds}..remove(orderId);
    state = state.copyWith(count: updatedSet.length, unseenOrderIds: updatedSet);
  }

  void reset() {
    state = UnattendedOrderState(count: 0, unseenOrderIds: {});
  }
}

final unattendedOrderCountProvider =
    StateNotifierProvider<UnattendedOrderCountNotifier, UnattendedOrderState>(
  (ref) => UnattendedOrderCountNotifier(),
);