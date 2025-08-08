// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../../components/spinner.dart';
// import '../../../../components/webview.dart';
// import '../../../../data/enums.dart';
// import '../../../../data/models/orders.dart';
// import '../../../../data/network/api_services/dispute.dart';
// import '../../../../data/network/api_services/orders.dart';
// import '../../../../routers/router.dart';
// import '../../../../utils/providers.dart';
// import '../../../../utils/toast.dart';
// import '../../../order_details/regular/components/modals.dart';
// import '../../../orders/customer/provider.dart';
// import '../../../rate_vendor/page.dart';
// import '../../providers.dart';
// import 'abs_provider.dart';
//
// final customerRegularOrderDetailsAsyncNotifierProvider =
//     AsyncNotifierProviderFamily<CustomerPostOrderNotifier, CustomerOrderDetails,
//         (String, bool)>(CustomerPostOrderNotifier.new);
//
// class CustomerPostOrderNotifier
//     extends VendorRegularOrderNotifier<CustomerOrderDetails, (String, bool)> {
//   final _stateProvider = customerOrdersPageProvider;
//   late final OrderDetailsPageNotifier _mainNotifier =
//       ref.read(orderDetailsPageStateProvider(arg.$1).notifier);
//
//   RegularOrder? _order;
//   bool? _wasCanceled;
//
//   @override
//   Future<CustomerOrderDetails> fetchData((String, bool) arg) async {
//     final fetchFull = arg.$2 && !state.hasValue;
//     final result = await OrdersController.getCustomerOrderDetails(
//         arg.$1, fetchFull, false);
//
//     if (result.order != null) _order = result.order;
//     return result.copyWith(order: _order);
//   }
//
//   void onPopInvokedWithResult(BuildContext context, bool didPop) {
//     if (!didPop) pop(context, _wasCanceled);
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
//     _wasCanceled = true;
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
//   void onEditOrder(BuildContext context) {}
//
//   Future<void> onMakePayment(BuildContext context) async {
//     showSpinnerDialog(context);
//     final result =
//         await OrdersController.generateRegularOrderPaymentLink(arg.$1);
//
//     if (!context.mounted) return;
//     pop(context);
//
//     if (result.hasError) return showToast(result.error!.message);
//
//     final queryParams = await pushNamed(
//       context,
//       WebViewPage.routeName,
//       arguments: result.data!,
//     );
//
//     if (queryParams is! Map) return;
//
//     if (!context.mounted) return;
//     showSpinnerDialog(context);
//     final response = await OrdersController.verifyTransactions(
//       transactionId: queryParams['transaction_id'],
//       uniqueReference: queryParams['tx_ref'],
//     );
//
//     if (!context.mounted) return;
//     pop(context);
//
//     if (response.hasError) return showToast(response.error!.message);
//
//     final data = response.data!;
//
//     if (!data.status.isSuccessful) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Your transaction is ${data.status.label}')),
//       );
//       return;
//     }
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Price proposed successfully!')),
//     );
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(
//       status: RegularOrderStatus.$Completed,
//     );
//     state = AsyncData(value);
//
//     /// Find and update orderDetails (if exists)
//     /// from the 'ALL' and 'Active' tab.
//     for (var tab in [OrderTab.$All, OrderTab.$Active]) {
//       if (!ref.exists(_stateProvider(tab))) continue;
//       final notifier = ref.read(_stateProvider(tab).notifier);
//       notifier.updateStatusDateChanged(arg.$1, data.statusDateChanged);
//     }
//   }
//
//   Future<void> onReviewOrder(BuildContext context) async {
//     final result = await pushNamed(
//       context,
//       RateVendorPage.routeName,
//       arguments: (arg.$1, true),
//     );
//
//     if (result == true && context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Review sent successfully')),
//       );
//
//       /// Update the state of the orderDetails tied to this page.
//       final value = state.value!.copyWith(hasReviewed: true);
//       state = AsyncData(value);
//     }
//   }
//
//   Future<void> onWhereIsMyVendor(
//       BuildContext context, String vendorName) async {
//     await showModalBottomSheet(
//       context: context,
//       showDragHandle: true,
//       sheetAnimationStyle: AnimationStyle(
//         duration: const Duration(milliseconds: 500),
//       ),
//       builder: (_) {
//         return WhereIsMyVendorModal(
//           id: arg.$1,
//           vendorName: vendorName,
//         );
//       },
//     );
//   }
//
//   Future<void> onConfirmInProgress(BuildContext context) async {
//     _mainNotifier.updateLoadingButton(BtnLoadingStates.confirmInProgress, true);
//     final response =
//         await OrdersController.confirmOrderInProgress(arg.$1, true);
//     _mainNotifier.updateLoadingButton(
//         BtnLoadingStates.confirmInProgress, false);
//
//     if (response.hasError) return showToast(response.error!.message);
//
//     if (!context.mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Confirmation was success')),
//     );
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(
//       status: RegularOrderStatus.$Started,
//       startAgreed: true,
//     );
//     state = AsyncData(value);
//
//     /// Find and update orderDetails (if exists)
//     /// from the 'ALL' and 'Active' tab.
//     for (var tab in [OrderTab.$All, OrderTab.$Active]) {
//       if (!ref.exists(_stateProvider(tab))) continue;
//       final notifier = ref.read(_stateProvider(tab).notifier);
//       notifier.updateStatusDateChanged(arg.$1, response.data!);
//     }
//   }
//
//   Future<void> onServiceHasStarted(BuildContext context) async {
//     _mainNotifier.updateLoadingButton(BtnLoadingStates.serviceNotStarted, true);
//     final response =
//         await OrdersController.confirmOrderInProgress(arg.$1, false);
//     _mainNotifier.updateLoadingButton(
//         BtnLoadingStates.serviceNotStarted, false);
//
//     if (response.hasError) return showToast(response.error!.message);
//
//     /// Update the state of the orderDetails tied to this page.
//     final value = state.value!.copyWith(startAgreed: false);
//     state = AsyncData(value);
//
//     /// Find and update orderDetails (if exists)
//     /// from the 'ALL' and 'Active' tab.
//     for (var tab in [OrderTab.$All, OrderTab.$Active]) {
//       if (!ref.exists(_stateProvider(tab))) continue;
//       final notifier = ref.read(_stateProvider(tab).notifier);
//       notifier.updateStatusDateChanged(arg.$1, response.data!);
//     }
//
//     if (!context.mounted) return;
//
//     final canCancel = await showModalBottomSheet<bool?>(
//       context: context,
//       showDragHandle: true,
//       builder: (_) => const OrderNotStartedModal(),
//     );
//
//     if (!context.mounted || canCancel != true) return;
//
//     onCancelOrder(context, 'Are you sure you want to continue?');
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
