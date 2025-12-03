import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/enums.dart';
import '../../../../data/models/orders.dart';
import '../../../../data/network/api_services/dispute.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../utils/providers.dart';
import '../../../orders/vendor/provider.dart';
import '../../providers.dart';
import 'abs_provider.dart';

final vendorRegularOrderDetailsAsyncNotifierProvider =
    AsyncNotifierProviderFamily<
        VendorRegularOrderDetailsNotifier,
        VendorOrderDetails,
        RegularOrderProviderArg>(VendorRegularOrderDetailsNotifier.new);

class VendorRegularOrderDetailsNotifier extends VendorRegularOrderNotifier<
    VendorOrderDetails, RegularOrderProviderArg> {
  final _stateProvider = vendorOrdersPageProvider;
  late final OrderDetailsPageNotifier _mainNotifier =
      ref.read(orderDetailsPageStateProvider(arg.orderId).notifier);

  RegularOrder? _order;

  @override
  Future<VendorOrderDetails> fetchData(RegularOrderProviderArg arg, {bool forceFresh = false}) async {
    // Force fresh data if explicitly requested (e.g., from SignalR update)
    final shouldFetchFull = forceFresh || (arg.fetchFull && !state.hasValue);
    
    final result = await OrdersController.getVendorOrderDetails(
        arg.orderId, shouldFetchFull);

    if (result.order != null) _order = result.order;

    return result.copyWith(order: _order);
  }

  Future<void> onCancelOrder(
    BuildContext context, [
    String? message,
    DateTime? statusDateChanged,
  ]) async {
    statusDateChanged ??= await _mainNotifier.cancelOrder(context, message);

    if (statusDateChanged == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Cancelled,
      cancelledByCurrentUser: true,
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);

      notifier.updateStatus(arg.orderId, value.status);
      notifier.updateStatusDateChanged(arg.orderId, statusDateChanged);
    }
  }

  Future<void> onDeclineOrder(BuildContext context) async {
    final didDecline = await declineOrder(context);

    if (didDecline != true) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Rejected,
      cancelledByCurrentUser: true,
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, value.status);
    }
  }

  Future<void> onAcceptOrder(BuildContext context) async {
    final statusDateChanged = await acceptOrder(context);

    if (statusDateChanged == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Accepted,
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, value.status);
    }
  }

  Future<void> onAcceptOrderPrice(BuildContext context) async {
    final result = await acceptOrderPrice(context, 'vendor');

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(priceAgreed: true);
    state = AsyncData(value);
    
    // Invalidate order lists to reflect changes
    ref.invalidate(_stateProvider);
  }

  Future<void> onSetOrderPrice(BuildContext context, num? price) async {
    final (setPriceResult, cancelResult) = await setOrderPrice(context, price);

    if (cancelResult != null) return onCancelOrder(context, null, cancelResult);

    if (setPriceResult == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      price: setPriceResult,
      priceLastProposedByCurrentUser: true,
    );
    state = AsyncData(value);

    // Invalidate order list to refresh with all updated fields (price, priceLastProposedByCurrentUser, etc.)
    ref.invalidate(_stateProvider);
  }

  Future<void> onMarkAsInProgress(BuildContext context) async {
    final result = await markOrderAsInProgress(context);

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    const status = RegularOrderStatus.$PendingStartConfirmation;
    final currentStartAgreed = state.value!.startAgreed;
    final value = state.value!.copyWith(
      status: status,
      startAgreed: null, // Reset to null (waiting for customer confirmation)
      startAgreementReinitiated: currentStartAgreed == false, // true if customer previously said no
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, status);
    }
    
    // Invalidate pending actions to refresh the banner with updated status
    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onMarkAsComplete(BuildContext context) async {
    final result = await markAsComplete(context);

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    const status = RegularOrderStatus.$AwaitingPayment;
    final value = state.value!.copyWith(status: status);
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, status);
    }

    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onReportIssue(BuildContext context) async {
    final result = await _mainNotifier.reportIssue(context, false);
    if (result != true) return;

    /// Update the state of the orderDetails tied to this page.
    final userId = ref.read(userProfileProvider)!.id;
    final dispute = Dispute(
      createdById: userId,
      status: DisputeStatus.$Pending,
    );
    final value = state.value!.copyWith(dispute: dispute);
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateOnHold(arg.orderId, true);
    }
  }
}
