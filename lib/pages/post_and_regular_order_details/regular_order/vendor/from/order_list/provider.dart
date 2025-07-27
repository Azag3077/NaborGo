import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../data/enums.dart';
import '../../../../../../data/models/customer_orders.dart';
import '../../../../../../data/models/vendor_orders.dart';
import '../../../../../../data/network/api_services/dispute.dart';
import '../../../../../../data/network/api_services/orders.dart';
import '../../../../../../utils/providers.dart';
import '../../../../../orders/vendor/provider.dart';
import '../../../../providers.dart';
import '../../provider.dart';

final vendorRegularOrderFromOrderListProvider =
    AsyncNotifierProviderFamily<_Notifier, VendorOrderDetails, String>(
        _Notifier.new);

class _Notifier extends VendorRegularOrderNotifier<VendorOrderDetails, String> {
  final _parentProvider = vendorOrdersFutureNotifierProvider;
  late final OrderDetailsPageNotifier _mainNotifier =
      ref.read(orderDetailsPageStateProvider(arg).notifier);

  @override
  Future<VendorOrderDetails> fetchData(String arg) async =>
      await OrdersController.getVendorOrderDetails(arg);

  Future<void> onCancelOrder(
    BuildContext context, [
    String? message,
    DateTime? statusDateChanged,
  ]) async {
    statusDateChanged ??= await cancelOrder(context, message);

    if (statusDateChanged == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Cancelled,
      cancelledByCurrentUser: true,
    );
    state = AsyncData(value);

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in [null, ...OrderTab.values]) {
      final provider = _parentProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab == null || tab.isCancelled) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updateStatus(arg, value.status);
        notifier.updateStatusDateChanged(arg, statusDateChanged);
      } else {
        /// Remove order from every other possible tabs if exits.
        notifier.removeSingle(arg);
      }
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

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in [null, ...OrderTab.values]) {
      final provider = _parentProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab == null || tab.isCancelled) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updateStatus(arg, value.status);
      } else {
        /// Remove order from every other possible tabs if exits.
        notifier.removeSingle(arg);
      }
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

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [null, OrderTab.$Active]) {
      final provider = _parentProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);
      notifier.updateStatus(arg, value.status);
    }
  }

  Future<void> onAcceptOrderPrice(BuildContext context) async {
    final result = await acceptOrderPrice(context, 'vendor');

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(priceAgreed: true);
    state = AsyncData(value);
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

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in [null, ...OrderTab.values]) {
      final provider = _parentProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab == null || tab.isActive) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updatePrice(arg, setPriceResult);
      }
    }
  }

  Future<void> onMarkAsInProgress(BuildContext context) async {
    final result = await markOrderAsInProgress(context);

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    const status = RegularOrderStatus.$PendingStartConfirmation;
    final value = state.value!.copyWith(status: status);
    state = AsyncData(value);

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in [null, ...OrderTab.values]) {
      final provider = _parentProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab == null || tab.isActive) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updateStatus(arg, status);
      }
    }
  }

  Future<void> onMarkAsComplete(BuildContext context) async {
    final result = await markAsComplete(context);

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    const status = RegularOrderStatus.$AwaitingPayment;
    final value = state.value!.copyWith(status: status);
    state = AsyncData(value);

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in [null, ...OrderTab.values]) {
      final provider = _parentProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab == null || tab.isActive) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updateStatus(arg, status);
      }
    }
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

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [null, OrderTab.$Active]) {
      if (ref.exists(_parentProvider(tab))) {
        final notifier = ref.read(_parentProvider(tab).notifier);
        notifier.updateOnHold(arg, true);
      }
    }
  }
}
