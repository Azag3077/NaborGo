import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderDetailsPageStateProvider =
    NotifierProviderFamily<OrderDetailsPageNotifier, OrderDetailsPageState, String>(OrderDetailsPageNotifier.new);

enum BtnLoadingStates {
  accept,
  decline,
  cancel,
  mark,
  confirmInProgress,
  serviceNotStarted,
}

class OrderDetailsPageState {
  const OrderDetailsPageState({
    this.isSilentlyReloading = false,
    this.imageGridIsExpanded = true,
    this.buttonLoadingStates = const {},
  });

  final bool isSilentlyReloading;
  final bool imageGridIsExpanded;
  final Set<BtnLoadingStates> buttonLoadingStates;

  OrderDetailsPageState copyWith({
    bool? isSilentlyReloading,
    bool? imageGridIsExpanded,
    Set<BtnLoadingStates>? buttonLoadingStates,
  }) {
    return OrderDetailsPageState(
      isSilentlyReloading: isSilentlyReloading ?? this.isSilentlyReloading,
      imageGridIsExpanded: imageGridIsExpanded ?? this.imageGridIsExpanded,
      buttonLoadingStates: buttonLoadingStates ?? this.buttonLoadingStates,
    );
  }

  Set<BtnLoadingStates> get _list => buttonLoadingStates;

  bool get isAccepting => _list.contains(BtnLoadingStates.accept);

  bool get isDeclining => _list.contains(BtnLoadingStates.decline);

  bool get isMarking => _list.contains(BtnLoadingStates.mark);

  bool get isCanceling => _list.contains(BtnLoadingStates.cancel);

  bool get isConfirmingProgress =>
      _list.contains(BtnLoadingStates.confirmInProgress);

  bool get isServiceNotStarted =>
      _list.contains(BtnLoadingStates.serviceNotStarted);
}

class OrderDetailsPageNotifier extends FamilyNotifier<OrderDetailsPageState, String> {
  @override
  OrderDetailsPageState build(String arg) => const OrderDetailsPageState();

  void copyWith({
    bool? isSilentlyReloading,
    bool? imageGridIsExpanded,
  }) {
    state = state.copyWith(
      isSilentlyReloading: isSilentlyReloading ?? state.isSilentlyReloading,
      imageGridIsExpanded: imageGridIsExpanded ?? state.imageGridIsExpanded,
    );
  }

  void toggleImageGridExpansion() =>
      state = state.copyWith(imageGridIsExpanded: !state.imageGridIsExpanded);

  void updateLoadingButton(BtnLoadingStates btn, bool append) {
    if (append) {
      final value = {...state.buttonLoadingStates, btn};
      state = state.copyWith(buttonLoadingStates: value);
    } else {
      final values = Set.from(state.buttonLoadingStates);
      values.remove(btn);
      state = state.copyWith(buttonLoadingStates: {...values});
    }
  }
}
