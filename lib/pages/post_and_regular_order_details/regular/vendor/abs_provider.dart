import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/models/orders.dart';
import '../../../../data/network/api_services/notifications.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/providers.dart';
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

  void _onStart() => WidgetsBinding.instance.addPostFrameCallback((_) async {
        ref.read(activeOrderDetailsIdProvider.notifier).state = arg.orderId;

        // Mark notifications for this order as read
        try {
          await NotificationsController.markAsReadByEntity(
            entityId: arg.orderId,
            screenIdentifier: 2,
          );
        } catch (e) {
          // Silently fail - marking as read is not critical
        }

        ref.invalidate(orderDetailsUnreadCountProvider);
      });

  void _onCancel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mainNotifier.updateSilentlyReloading(true);
      ref.invalidate(activeOrderDetailsIdProvider);
    });
  }

  Future<void> _onResume() async {
    _onStart();
    state = await AsyncValue.guard(
        () async => await fetchData(arg, forceFresh: true));
    _mainNotifier.updateSilentlyReloading(false);
  }

  void _stopSilentlyReloadingAnim() =>
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => _mainNotifier.updateSilentlyReloading(false));

  Future<void> updateState() async {
    _mainNotifier.updateSilentlyReloading(true);
    await Future.delayed(const Duration(milliseconds: 500));
    state = await AsyncValue.guard(
        () async => await fetchData(arg, forceFresh: true));
    _mainNotifier.updateSilentlyReloading(false);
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
    final details = state.value;

    if (price == null) {
      await showDialog<bool?>(
        context: context,
        builder: (_) => ProposePriceDialog(
          notifier: notifier,
          serviceMayRequireMaterialCost: (details as VendorOrderDetails?)?.serviceMayRequireMaterialCost ?? false,
          initialRequireMaterialCost: (details as VendorOrderDetails?)?.requiresMaterialCost ?? false,
          callback: (context, price, requireMaterialCost) async {
            return setPriceResult = await _setOrderPrice(context, price, requireMaterialCost);
          },
        ),
      );
    } else {
      await showDialog<bool?>(
        context: context,
        builder: (_) => RenegotiateDialog(
          price: price,
          notifier: notifier,
          serviceMayRequireMaterialCost: (details as VendorOrderDetails?)?.serviceMayRequireMaterialCost ?? false,
          initialRequireMaterialCost: (details as VendorOrderDetails?)?.requiresMaterialCost ?? false,
          onProposePrice: (context, price, requireMaterialCost) async {
            return setPriceResult = await _setOrderPrice(context, price, requireMaterialCost);
          },
          onCancelOrder: (context) async {
            cancelResult = await _mainNotifier.cancelOrder(context);
            if (context.mounted) pop(context);
          },
        ),
      );
    }

return (setPriceResult, cancelResult);
}

Future<num?> _setOrderPrice(BuildContext context, num price, bool requireMaterialCost) async {
  final response = await OrdersController.setOrderPrice(arg.orderId, price, requireMaterialCost: requireMaterialCost);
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

  Future<bool?> markOrderAsInProgress(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.mark, true);
    final response = await OrdersController.markOrderAsInProgress(arg.orderId);
    _mainNotifier.updateLoadingButton(BtnLoadingStates.mark, false);
    if (!context.mounted) return null;

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return null;
    }

    showSnackBar(
      'Order marked as in progress!',
      SnackBarType.success,
    );

    return true;
  }

  Future<DateTime?> markAsComplete(BuildContext context) async {
    // Show confirmation dialog
    final didConfirm = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const CompleteOrderModal(),
    );

    if (didConfirm != true) return null;

    if (!context.mounted) return null;
    showSpinnerDialog(context);
    final result = await OrdersController.completeOrder(arg.orderId, false);
    if (!context.mounted) return null;
    pop(context);

    if (result.hasError) {
      showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
      return null;
    }

    showSnackBar(
      'Order marked as completed successfully!',
      SnackBarType.success,
    );

    return result.data;
  }
}
