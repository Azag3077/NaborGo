// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../../data/enums.dart';
// import '../../../../data/models/orders.dart';
// import '../../../../data/network/api_services/dispute.dart';
// import '../../../../data/network/api_services/orders.dart';
// import '../../../../utils/providers.dart';
// import '../../../orders/vendor/provider.dart';
// import '../../providers.dart';
// import 'abs_provider.dart';
//
// final vendorRegularOrderDetailsAsyncNotifierProvider =
//     AsyncNotifierProviderFamily<
//         VendorRegularOrderDetailsNotifier,
//         VendorOrderDetails,
//         (String, bool)>(VendorRegularOrderDetailsNotifier.new);
//
// class VendorRegularOrderDetailsNotifier
//     extends VendorRegularOrderNotifier<VendorOrderDetails, (String, bool)> {
//   final _stateProvider = vendorOrdersFutureNotifierProvider;
//   late final OrderDetailsPageNotifier _mainNotifier =
//       ref.read(orderDetailsPageStateProvider(arg.$1).notifier);
//
//   RegularOrder? _order;
//
//   @override
//   Future<VendorOrderDetails> fetchData((String, bool) arg) async {
//     final fetchFull = arg.$2 && !state.hasValue;
//     final result =
//         await OrdersController.getVendorOrderDetails(arg.$1, fetchFull);
//
//     if (result.order != null) _order = result.order;
//
//     return result.copyWith(order: _order);
//   }
//
//   Future<void> onCancelOrder(
//     BuildContext context, [
//     String? message,
//     DateTime? statusDateChanged,
//   ]) async {
//     statusDateChanged ??= await _mainNotifier.cancelOrder(context, message);
//
//     if (statusDateChanged == null) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(
//       status: RegularOrderStatus.$Cancelled,
//       cancelledByCurrentUser: true,
//     );
//     state = AsyncData(value);
//
//     /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
//     /// In 'Cancelled' tab, replace with the update orderDetails instead.
//     for (var tab in OrderTab.values) {
//       final provider = _stateProvider(tab);
//       if (!ref.exists(provider)) continue;
//       final notifier = ref.read(provider.notifier);
//
//       if (tab.isAll || tab.isCancelled) {
//         /// Update order in the 'All' and 'Cancelled' tab if exits.
//         notifier.updateStatus(arg.$1, value.status);
//         notifier.updateStatusDateChanged(arg.$1, statusDateChanged);
//       } else {
//         /// Remove order from every other possible tabs if exits.
//         notifier.removeSingle(arg.$1);
//       }
//     }
//   }
//
//   Future<void> onDeclineOrder(BuildContext context) async {
//     final didDecline = await declineOrder(context);
//
//     if (didDecline != true) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(
//       status: RegularOrderStatus.$Rejected,
//       cancelledByCurrentUser: true,
//     );
//     state = AsyncData(value);
//
//     /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
//     /// In 'Cancelled' tab, replace with the update orderDetails instead.
//     for (var tab in OrderTab.values) {
//       final provider = _stateProvider(tab);
//       if (!ref.exists(provider)) continue;
//       final notifier = ref.read(provider.notifier);
//
//       if (tab.isAll || tab.isCancelled) {
//         /// Update order in the 'All' and 'Cancelled' tab if exits.
//         notifier.updateStatus(arg.$1, value.status);
//       } else {
//         /// Remove order from every other possible tabs if exits.
//         notifier.removeSingle(arg.$1);
//       }
//     }
//   }
//
//   Future<void> onAcceptOrder(BuildContext context) async {
//     final statusDateChanged = await acceptOrder(context);
//
//     if (statusDateChanged == null) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(
//       status: RegularOrderStatus.$Accepted,
//     );
//     state = AsyncData(value);
//
//     /// Find and update orderDetails (if exists)
//     /// from the 'ALL' and 'Active' tab.
//     for (var tab in [OrderTab.$All, OrderTab.$Active]) {
//       final provider = _stateProvider(tab);
//       if (!ref.exists(provider)) continue;
//       final notifier = ref.read(provider.notifier);
//       notifier.updateStatus(arg.$1, value.status);
//     }
//   }
//
//   Future<void> onAcceptOrderPrice(BuildContext context) async {
//     final result = await acceptOrderPrice(context, 'vendor');
//
//     if (result == null) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(priceAgreed: true);
//     state = AsyncData(value);
//   }
//
//   Future<void> onSetOrderPrice(BuildContext context, num? price) async {
//     final (setPriceResult, cancelResult) = await setOrderPrice(context, price);
//
//     if (cancelResult != null) return onCancelOrder(context, null, cancelResult);
//
//     if (setPriceResult == null) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(
//       price: setPriceResult,
//       priceLastProposedByCurrentUser: true,
//     );
//     state = AsyncData(value);
//
//     /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
//     /// In 'Cancelled' tab, replace with the update orderDetails instead.
//     for (var tab in OrderTab.values) {
//       final provider = _stateProvider(tab);
//       if (!ref.exists(provider)) continue;
//       final notifier = ref.read(provider.notifier);
//
//       if (tab.isAll || tab.isActive) {
//         /// Update order in the 'All' and 'Cancelled' tab if exits.
//         notifier.updatePrice(arg.$1, setPriceResult);
//       }
//     }
//   }
//
//   Future<void> onMarkAsInProgress(BuildContext context) async {
//     final result = await markOrderAsInProgress(context);
//
//     if (result == null) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     const status = RegularOrderStatus.$PendingStartConfirmation;
//     final value = state.value!.copyWith(status: status);
//     state = AsyncData(value);
//
//     /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
//     /// In 'Cancelled' tab, replace with the update orderDetails instead.
//     for (var tab in OrderTab.values) {
//       final provider = _stateProvider(tab);
//       if (!ref.exists(provider)) continue;
//       final notifier = ref.read(provider.notifier);
//
//       if (tab.isAll || tab.isActive) {
//         /// Update order in the 'All' and 'Cancelled' tab if exits.
//         notifier.updateStatus(arg.$1, status);
//       }
//     }
//   }
//
//   Future<void> onMarkAsComplete(BuildContext context) async {
//     final result = await markAsComplete(context);
//
//     if (result == null) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     const status = RegularOrderStatus.$AwaitingPayment;
//     final value = state.value!.copyWith(status: status);
//     state = AsyncData(value);
//
//     /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
//     /// In 'Cancelled' tab, replace with the update orderDetails instead.
//     for (var tab in OrderTab.values) {
//       final provider = _stateProvider(tab);
//       if (!ref.exists(provider)) continue;
//       final notifier = ref.read(provider.notifier);
//
//       if (tab.isAll || tab.isActive) {
//         /// Update order in the 'All' and 'Cancelled' tab if exits.
//         notifier.updateStatus(arg.$1, status);
//       }
//     }
//   }
//
//   Future<void> onReportIssue(BuildContext context) async {
//     final result = await _mainNotifier.reportIssue(context, false);
//     if (result != true) return;
//
//     /// Update the state of the orderDetails tied to this page.
//     final userId = ref.read(userProfileProvider)!.id;
//     final dispute = Dispute(
//       createdById: userId,
//       status: DisputeStatus.$Pending,
//     );
//     final value = state.value!.copyWith(dispute: dispute);
//     state = AsyncData(value);
//
//     /// Find and update orderDetails (if exists)
//     /// from the 'ALL' and 'Active' tab.
//     for (var tab in [OrderTab.$All, OrderTab.$Active]) {
//       if (ref.exists(_stateProvider(tab))) {
//         final notifier = ref.read(_stateProvider(tab).notifier);
//         notifier.updateOnHold(arg.$1, true);
//       }
//     }
//   }
// }
