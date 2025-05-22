import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/customer_orders.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/router.dart';
import '../../../../utils/toast.dart';
import '../components/modals.dart';

enum LoadableButton {
  accept,
  cancel,
  confirmInProgress,
  serviceNotStarted,
}

final loadingStateProvider =
    StateProvider.family<Set<LoadableButton>, String>((_, __) => {});

final isAcceptingStateProvider =
    StateProvider.family<bool, String>((_, __) => false);

final isCancelingStateProvider =
    StateProvider.family<bool, String>((_, __) => false);

final customerRegularOrderDetailsPageProvider =
    AsyncNotifierProviderFamily<_Notifier, CustomerOrderDetails, String>(
        _Notifier.new);

class _Notifier extends FamilyAsyncNotifier<CustomerOrderDetails, String> {
  @override
  Future<CustomerOrderDetails> build(String args) async {
    ref.onResume(_onResume);

    final hasValue = state.hasValue;
    final data = await OrdersController.getCustomerOrderDetails(args, hasValue);

    if (!hasValue) return data;

    return state.value!.merge(data);
  }

  void _onResume() => ref.invalidateSelf();

  Future<void> onAcceptPrice(BuildContext context, String id) async {
    ref.read(isAcceptingStateProvider(id).notifier).state = true;
    final result = await OrdersController.acceptOrderPrice(id);
    ref.read(isAcceptingStateProvider(id).notifier).state = false;

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price accepted!')),
    );

    /// TODO: Update the status at this point.
    // const status = FeedResponseStatus.$Accepted;
    // ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    // ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> _onProposeNewPrice(
    BuildContext context,
    String id,
    String price,
  ) async {
    final result = await OrdersController.priceOrderPrice(id, price);

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price proposed successfully!')),
    );

    pop(context);

    /// TODO: Update the status at this point.
    // const status = FeedResponseStatus.$Accepted;
    // ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    // ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> onCancelOrder(
    BuildContext context,
    String id, [
    String? message,
  ]) async {
    final notifier = ValueNotifier<bool>(false);

    await showModalBottomSheet<bool?>(
      context: context,
      enableDrag: false,
      showDragHandle: true,
      builder: (_) => CancelAlertModal(
        message: message,
        notifier: notifier,
        callback: (context) => _cancelOrder(context, id),
      ),
    );

    notifier.dispose();
  }

  Future<void> _cancelOrder(BuildContext context, String id) async {
    ref.read(isCancelingStateProvider(id).notifier).state = true;
    final result = await OrdersController.cancelOrderPrice(id);
    ref.read(isCancelingStateProvider(id).notifier).state = false;

    if (!context.mounted) return;

    if (result.hasError) return showToast(result.error!.message);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order canceled successfully!')),
    );

    pop(context);

    /// TODO: Update the status at this point.
    // const status = FeedResponseStatus.$Accepted;
    // ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    // ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> onProposePrice(
    BuildContext context,
    String id,
    num price,
  ) async {
    final notifier = ValueNotifier<bool>(false);

    final shouldPropose = await showDialog<bool?>(
      context: context,
      builder: (_) => RenegotiateDialog(
        price: price,
        notifier: notifier,
        onCancelOrder: (context) => onCancelOrder(context, id),
      ),
    );

    notifier.dispose();

    if (!context.mounted || shouldPropose == null) return;

    if (shouldPropose) return _showPriceDialog(context, id);
  }

  Future<void> _showPriceDialog(BuildContext context, String id) async {
    final notifier = ValueNotifier<bool>(false);

    await showDialog(
      context: context,
      builder: (_) => ProposeNewPriceDialog(
        notifier: notifier,
        callback: (context, price) => _onProposeNewPrice(context, id, price),
      ),
    );
    notifier.dispose();
  }

  void onChatUser(BuildContext context, String id) {}

  Future<void> onConfirmInProgress(BuildContext context, String id) async {
    ref.read(isAcceptingStateProvider(id).notifier).state = true;
    final result = await OrdersController.confirmOrderInProgress(id, true);
    ref.read(isAcceptingStateProvider(id).notifier).state = false;

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Confirmation was success')),
    );

    /// TODO: Update the status at this point.
    // const status = FeedResponseStatus.$Accepted;
    // ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    // ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> onServiceHasStarted(BuildContext context, String id) async {
    _updateLoadingButton(LoadableButton.serviceNotStarted, true);
    final result = await OrdersController.confirmOrderInProgress(id, true);
    _updateLoadingButton(LoadableButton.serviceNotStarted, false);

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    final canCancel = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const OrderNotStartedModal(),
    );

    if (!context.mounted || canCancel != true) return;

    onCancelOrder(context, id, 'Are you sure you want to continue?');
  }

  void _updateLoadingButton(LoadableButton btn, bool append) =>
      ref.read(loadingStateProvider(arg).notifier).update((loadingButtons) {
        if (append) return {...loadingButtons, btn};

        loadingButtons.remove(btn);
        return {...loadingButtons};
      });

  void onEditOrderDetails(BuildContext context, String id) {}
}
