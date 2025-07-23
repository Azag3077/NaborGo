import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../data/network/api_services/orders.dart';
import '../../../../../../utils/toast.dart';

// final shouldShowBannerStateProvider = FutureProvider.autoDispose<bool>(
//     (_) async =>
//         await Future.delayed(const Duration(milliseconds: 500), () => true));
enum LoadableButton {
  accept,
  cancel,
  confirmInProgress,
  serviceNotStarted,
}

final loadingStateProvider =
    StateProvider.family<Set<LoadableButton>, String>((_, __) => {});

final vendorStatusBannerStateProvider =
    AutoDisposeNotifierProviderFamily<_Notifier, bool, String>(_Notifier.new);

class _Notifier extends AutoDisposeFamilyNotifier<bool, String> {
  @override
  bool build(String orderId) {
    _initialize();
    return false;
  }

  Future<void> _initialize() async => await Future.delayed(
      const Duration(milliseconds: 500), () => state = true);

  void onDeclineOrder() {}

  Future<void> onAcceptOrder(BuildContext context) async {
    _updateLoadingButton(LoadableButton.accept, true);
    final response = await OrdersController.acceptOrder(arg);
    _updateLoadingButton(LoadableButton.accept, false);

    if (response.hasError) return showToast(response.error!.message);

    if (!context.mounted) return;
    // statusDateChanged
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price accepted!')),
    );

    // /// Update the state of the orderDetails tied to this page.
    // final orderDetails = state.value!;
    // final extraDetails = orderDetails.extraDetails!;
    // final value = orderDetails.copyWith(
    //   extraDetails: extraDetails.copyWith(priceAgreed: true),
    // );
    // state = AsyncData(value);
    //
    // /// Find and update orderDetails (if exists)
    // /// from the 'ALL' and 'Active' tab.
    // for (var tab in [null, OrderTab.$Active]) {
    //   if (!ref.exists(customerOrdersPageProvider(tab))) continue;
    //   final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
    //   notifier.updateSingle(value);
    // }
  }

  void _updateLoadingButton(LoadableButton btn, bool append) {
    ref.read(loadingStateProvider(arg).notifier).update((loadingButtons) {
      if (append) return {...loadingButtons, btn};

      loadingButtons.remove(btn);
      return {...loadingButtons};
    });
  }
}
