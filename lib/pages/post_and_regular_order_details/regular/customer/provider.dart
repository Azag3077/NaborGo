import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/toast.dart';
import '../../../order_details/regular/components/modals.dart';
import '../../providers.dart';

abstract class VendorRegularOrderNotifier<State, Arg extends String>
    extends FamilyAsyncNotifier<State, Arg> {
  late final OrderDetailsPageNotifier _mainNotifier =
      ref.read(orderDetailsPageStateProvider(arg).notifier);

  FutureOr<State> fetchData(Arg arg);

  @override
  FutureOr<State> build(Arg arg) async {
    ref.onCancel(_onCancel);
    ref.onResume(_onResume);

    return await fetchData(arg);
  }

  void _onCancel() => WidgetsBinding.instance
      .addPostFrameCallback((_) => _mainNotifier.updateSilentlyReloading(true));

  Future<void> _onResume() async {
    state = await AsyncValue.guard(() async => await fetchData(arg));
    _mainNotifier.updateSilentlyReloading(false);
  }

  Future<bool?> declineOrder(BuildContext context) async {
    final didDecline = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const CancelAlertModal(
        title: 'Decline this order?',
        pryActBtnText: 'Yes, decline',
      ),
    );

    if (!context.mounted || didDecline != true) return null;

    return await _declineOrder(context);
  }

  Future<bool?> _declineOrder(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.decline, true);
    final response = await OrdersController.rejectOrder(arg);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.decline, false);
    if (!context.mounted) return null;

    if (response.hasError) {
      showToast(response.error!.message);
      return false;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order declined successfully!')),
    );

    return true;
  }

  Future<DateTime?> acceptOrder(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    final response = await OrdersController.acceptOrder(arg);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, false);
    if (!context.mounted) return null;

    if (response.hasError) {
      showToast(response.error!.message);
      return null;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order accepted successfully!')),
    );

    return response.data;
  }

  Future<bool?> acceptOrderPrice(BuildContext context, String userType) async {
    final didAccept = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => CancelAlertModal(
        title: 'Accept this price?',
        message: 'Are you sure you agree with the price set by the $userType?',
        pryActBtnText: 'Yes, accept',
      ),
    );

    if (!context.mounted || didAccept != true) return null;

    return await _acceptOrderPrice(context);
  }

  Future<bool?> _acceptOrderPrice(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    final response = await OrdersController.acceptOrderPrice(arg);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    if (!context.mounted) return null;

    if (response.hasError) {
      showToast(response.error!.message);
      return false;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price accepted successfully!')),
    );
    return true;
  }

  Future<DateTime?> cancelOrder(
    BuildContext context, [
    String? message,
  ]) async {
    final notifier = ValueNotifier<bool>(false);

    DateTime? result;

    await showModalBottomSheet<bool?>(
      context: context,
      enableDrag: false,
      showDragHandle: true,
      builder: (_) => CancelAlertModal(
        message: message,
        notifier: notifier,
        callback: (context, [_]) async => result = await _cancelOrder(context),
      ),
    );

    notifier.dispose();

    return result;
  }

  Future<DateTime?> _cancelOrder(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.cancel, true);
    final response = await OrdersController.cancelOrderPrice(arg);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.cancel, false);

    if (!context.mounted) return null;

    if (response.hasError) {
      showToast(response.error!.message);
      return null;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order canceled successfully!')),
    );

    pop(context);
    return response.data!.statusDateChanged;
  }

  Future<(num?, DateTime?)> setOrderPrice(
    BuildContext context,
    num? price,
  ) async {
    num? setPriceResult;
    DateTime? cancelResult;
    final notifier = ValueNotifier<bool>(false);

    if (price == null) {
      await showDialog<bool?>(
        context: context,
        builder: (_) => ProposePriceDialog(
          notifier: notifier,
          callback: (context, price) async =>
              setPriceResult = await _setOrderPrice(context, price),
        ),
      );
    } else {
      await showDialog<bool?>(
        context: context,
        builder: (_) => RenegotiateDialog(
          price: price,
          notifier: notifier,
          onProposePrice: (context, price) async =>
              setPriceResult = await _setOrderPrice(context, price),
          onCancelOrder: (context) async {
            cancelResult = await cancelOrder(context);
            if (context.mounted) pop(context);
          },
        ),
      );
    }

    return (setPriceResult, cancelResult);
  }

  Future<num?> _setOrderPrice(BuildContext context, num price) async {
    final response = await OrdersController.setOrderPrice(arg, price);
    if (!context.mounted) return null;

    if (response.hasError) {
      showToast(response.error!.message);
      return null;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price proposed successfully!')),
    );

    pop(context);
    return price;
  }

  Future<bool?> markOrderAsInProgress(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.mark, true);
    final response = await OrdersController.markOrderAsInProgress(arg);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.mark, false);
    if (!context.mounted) return null;

    if (response.hasError) {
      showToast(response.error!.message);
      return null;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order accepted successfully!')),
    );

    return true;
  }

  Future<DateTime?> markAsComplete(BuildContext context) async {
    showSpinnerDialog(context);
    final result = await OrdersController.completeOrder(arg, false);
    if (!context.mounted) return null;
    pop(context);

    if (result.hasError) {
      showToast(result.error!.message);
      return null;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order marked as completed successfully!')),
    );

    return result.data;
  }
}
