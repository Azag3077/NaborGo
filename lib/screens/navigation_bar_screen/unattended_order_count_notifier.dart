import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UnattendedOrderCountState {
  final int count;
  final Set<String> unseenOrderIds;

  UnattendedOrderCountState({required this.count, required this.unseenOrderIds});

  UnattendedOrderCountState copyWith({
    int? count,
    Set<String>? unseenOrderIds,
  }) {
    return UnattendedOrderCountState(
      count: count ?? this.count,
      unseenOrderIds: unseenOrderIds ?? this.unseenOrderIds,
    );
  }

  static UnattendedOrderCountState initial() => UnattendedOrderCountState(count: 0, unseenOrderIds: {});
}

class UnattendedOrderCountNotifier extends StateNotifier<UnattendedOrderCountState> {
  static const _unseenOrdersKey = 'unseen_orders';
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  UnattendedOrderCountNotifier() : super(UnattendedOrderCountState.initial());

  Future<void> loadFromStorage() async {
    final raw = await _secureStorage.read(key: _unseenOrdersKey);
    final unseen = raw == null ? <String>[] : raw.split(',');
    state = state.copyWith(unseenOrderIds: unseen.toSet(), count: unseen.length);
  }

  Future<void> increment(String orderId) async {
    if (state.unseenOrderIds.contains(orderId)) return;
    final updatedSet = {...state.unseenOrderIds, orderId};
    state = state.copyWith(count: updatedSet.length, unseenOrderIds: updatedSet);

    await _secureStorage.write(key: _unseenOrdersKey, value: updatedSet.join(','));
  }

  Future<void> markAsSeen(String orderId) async {
    final updatedSet = {...state.unseenOrderIds}..remove(orderId);
    state = state.copyWith(count: updatedSet.length, unseenOrderIds: updatedSet);

    await _secureStorage.write(key: _unseenOrdersKey, value: updatedSet.join(','));
  }
}

final unattendedOrderCountProvider =
    StateNotifierProvider<UnattendedOrderCountNotifier, UnattendedOrderCountState>(
  (ref) => UnattendedOrderCountNotifier(),
);