import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/snack_bar.dart';
import '../../../order_details/regular/components/modals.dart';
import '../../providers.dart';

abstract class VendorRegularOrderNotifier<State,
        Arg extends RegularOrderProviderArg>
    extends FamilyAsyncNotifier<State, Arg> {
  late final OrderDetailsPageNotifier _mainNotifier =
      ref.read(orderDetailsPageStateProvider(arg.orderId).notifier);

  FutureOr<State> fetchData(Arg arg, {bool forceFresh = false});

  @override
  FutureOr<State> build(Arg arg) async {
    _onStart();
    ref.onCancel(_onCancel);
    ref.onResume(_onResume);

    final result = await fetchData(arg);
    _stopSilentlyReloadingAnim();
    return result;
  }

  void _onStart() => WidgetsBinding.instance.addPostFrameCallback((_) =>
      ref.read(activeOrderDetailsIdProvider.notifier).state = arg.orderId);

  void _onCancel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mainNotifier.updateSilentlyReloading(true);
      ref.invalidate(activeOrderDetailsIdProvider);
    });
  }

  Future<void> _onResume() async {
    _onStart();
    state = await AsyncValue.guard(() async => await fetchData(arg));
    _mainNotifier.updateSilentlyReloading(false);
  }

  void _stopSilentlyReloadingAnim() =>
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => _mainNotifier.updateSilentlyReloading(false));

  Future<void> updateState() async {
    print('[CustomerProvider] updateState START for ${arg.orderId}');
    _mainNotifier.updateSilentlyReloading(true);
    
    // Small delay to let backend process the change
    print('[CustomerProvider] Waiting 500ms for backend to process...');
    await Future.delayed(const Duration(milliseconds: 500));
    
    print('[CustomerProvider] Calling fetchData with forceFresh=true...');
    final newState = await AsyncValue.guard(() async => await fetchData(arg, forceFresh: true));
    print('[CustomerProvider] fetchData returned, setting state...');
    print('[CustomerProvider] Old state hasValue: ${state.hasValue}, New state hasValue: ${newState.hasValue}');
    state = newState;
    print('[CustomerProvider] State set! Should trigger rebuild now.');
    _mainNotifier.updateSilentlyReloading(false);
    print('[CustomerProvider] updateState END');
  }

  Future<bool?> declineOrder(BuildContext context) async {
    final didDecline = await showDialog<bool?>(
      context: context,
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
    final response = await OrdersController.rejectOrder(arg.orderId);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.decline, false);
    if (!context.mounted) return null;

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return false;
    }

    showSnackBar(
      'Order declined successfully!',
      SnackBarType.success,
    );

    return true;
  }

  Future<DateTime?> acceptOrder(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    final response = await OrdersController.acceptOrder(arg.orderId);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, false);
    if (!context.mounted) return null;

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return null;
    }

    showSnackBar(
      'Order accepted successfully!',
      SnackBarType.success,
    );

    return response.data;
  }

  Future<bool?> acceptOrderPrice(BuildContext context, String userType) async {
    final didAccept = await showDialog<bool?>(
      context: context,
      builder: (_) => CancelAlertModal(
        title: 'Accept this price?',
        message: 'Are you sure you agree with the price set by the $userType?',
        pryActBtnText: 'Yes, accept',
        secActBtnText: 'Dismiss',
        isPositiveAction: true,
      ),
    );

    if (!context.mounted || didAccept != true) return null;

    return await _acceptOrderPrice(context);
  }

  Future<bool?> _acceptOrderPrice(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    final response = await OrdersController.acceptOrderPrice(arg.orderId);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    if (!context.mounted) return null;

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return false;
    }

    showSnackBar(
      'Price accepted successfully!',
      SnackBarType.success,
    );
    return true;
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
            cancelResult = await _mainNotifier.cancelOrder(context);
            if (context.mounted) pop(context);
          },
        ),
      );
    }

    return (setPriceResult, cancelResult);
  }

  Future<num?> _setOrderPrice(BuildContext context, num price) async {
    final response = await OrdersController.setOrderPrice(arg.orderId, price);
    if (!context.mounted) return null;

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return null;
    }

    showSnackBar(
      'Price proposed successfully!',
      SnackBarType.success,
    );

    pop(context);
    return price;
  }
}
