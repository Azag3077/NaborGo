import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../screens/chat/chat_screen_args.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/toast.dart';
import '../../../dispute/page.dart';
import '../../../order_details/regular/components/modals.dart';
import '../../../order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../providers.dart';

abstract class VendorRegularOrderNotifier<State, Arg extends String>
    extends FamilyAsyncNotifier<State, Arg> {
  late final OrderDetailsPageNotifier _pageNotifier =
      ref.read(orderDetailsPageStateProvider(arg).notifier);

  FutureOr<State> fetchData(Arg arg);

  @override
  FutureOr<State> build(Arg arg) async {
    ref.onCancel(_onCancel);
    ref.onResume(_onResume);

    return await fetchData(arg);
  }

  void _onCancel() => WidgetsBinding.instance.addPostFrameCallback(
      (_) => _pageNotifier.copyWith(isSilentlyReloading: true));

  Future<void> _onResume() async {
    state = await AsyncValue.guard(() async => await fetchData(arg));
    _pageNotifier.copyWith(isSilentlyReloading: false);
  }

  void onViewDisputeThread(BuildContext context, String orderId) =>
      pushNamed(context, DisputePage.routeName, arguments: (orderId, true));

  // Future<void> onReportIssue(BuildContext context, String orderId) async {
  //   final didReport = await pushNamed(context, IssueReportPage.routeName,
  //       arguments: OrderDetailsRequest(id: orderId, isPost: true));
  //
  //   if (didReport != true) return;
  //
  //   /// Update the state of the orderDetails tied to this page.
  //   final userId = ref.read(userProfileProvider)!.id;
  //   final dispute = Dispute(
  //     createdById: userId,
  //     status: DisputeStatus.$Pending,
  //   );
  //
  //   final mainPageProvider = customerPostDetailsFutureProvider(arg);
  //   final prevValue = ref.read(mainPageProvider).value!;
  //   final value = prevValue.copyWith(dispute: dispute);
  //   ref.read(mainPageProvider.notifier).updateState(value);
  //
  //   /// Find and update orderDetails (if exists)
  //   /// from the 'ALL' and 'Active' tab.
  //   for (var tab in [null, OrderTab.$Active]) {
  //     if (ref.exists(customerOrdersPageProvider(tab))) {
  //       final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
  //       notifier.updateDispute(orderId, dispute);
  //     }
  //     if (ref.exists(vendorOrdersFutureNotifierProvider(tab))) {
  //       final notifier =
  //       ref.read(vendorOrdersFutureNotifierProvider(tab).notifier);
  //       notifier.updateDispute(orderId, dispute);
  //     }
  //   }
  // }
  //
  // Future<void> onMarkAsComplete(
  //     BuildContext context,
  //     OrderTab? orderTab,
  //     String? orderId,
  //     ) async {
  //   if (orderId == null) return;
  //
  //   showSpinnerDialog(context);
  //
  //   final result = await OrdersController.completePostOrder(arg);
  //
  //   if (!context.mounted) return;
  //
  //   pop(context);
  //
  //   if (result.hasError) return showToast(result.error!.message);
  //
  //   /// The request was success. Now update the state (status).
  //   const status = RegularOrderStatus.$AwaitingPayment;
  //   final notifier1 = ref.read(communityTabProvider.notifier);
  //   final notifier2 = ref.read(myResponseTabProvider.notifier);
  //   final cOrderListProvider = customerOrdersPageProvider(orderTab);
  //   final vOrderListProvider = vendorOrdersFutureNotifierProvider(orderTab);
  //   notifier1.updateStatus(arg, status);
  //   notifier2.updateStatus(arg, status);
  //   ref.read(cOrderListProvider.notifier).updateStatus(orderId, status);
  //   ref.read(vOrderListProvider.notifier).updateStatus(orderId, status);
  //
  //   /// Find and update orderDetails (if exists)
  //   /// from the 'ALL' and 'Active' tab.
  //   for (var tab in [null, OrderTab.$Active]) {
  //     if (ref.exists(customerOrdersPageProvider(tab))) {
  //       final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
  //       notifier.updateStatus(orderId, status);
  //     }
  //     if (ref.exists(vendorOrdersFutureNotifierProvider(tab))) {
  //       final notifier =
  //       ref.read(vendorOrdersFutureNotifierProvider(tab).notifier);
  //       notifier.updateStatus(orderId, status);
  //     }
  //   }
  //
  //   final mainPageProvider = customerPostDetailsFutureProvider(arg);
  //   final prevValue = ref.read(mainPageProvider).value!;
  //   final value = prevValue.copyWith(status: status);
  //   ref.read(mainPageProvider.notifier).updateState(value);
  // }

  void onChatUser(BuildContext context, String username) {
    ref.read(unreadOrderChatCountProvider.notifier).reset(arg);

    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isRegularOrder: true,
        orderId: arg,
        photoFileUri: null,
        username: username,
      ),
    );
  }

  void onCallUser(BuildContext context) {
    // showModalBottomSheet(
    //   context: context,
    //   builder: (_) {
    //     return BottomSheetLayout(
    //       title: 'Call ${state.value!.otherPartyName}',
    //       pryButtonText: Work4MeText.inAppCall,
    //       secButtonText: Work4MeText.dialNumber,
    //       onPryButton: () {
    //         pop(context);
    //         showToast('Feature coming soon');
    //       },
    //       onSecButton: () {
    //         pop(context);
    //         dialContact('08143780745');
    //       },
    //     );
    //   },
    // );
  }

  void onOpenMaps(String address) => openAddressOnMap(address);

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
    _pageNotifier.updateLoadingButton(BtnLoadingStates.decline, true);
    final response = await OrdersController.rejectOrder(arg);
    _pageNotifier.updateLoadingButton(BtnLoadingStates.decline, false);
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
    _pageNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    final response = await OrdersController.acceptOrder(arg);
    _pageNotifier.updateLoadingButton(BtnLoadingStates.accept, false);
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
    _pageNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    final response = await OrdersController.acceptOrderPrice(arg);
    _pageNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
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
    _pageNotifier.updateLoadingButton(BtnLoadingStates.cancel, true);
    final response = await OrdersController.cancelOrderPrice(arg);
    _pageNotifier.updateLoadingButton(BtnLoadingStates.cancel, false);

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
    _pageNotifier.updateLoadingButton(BtnLoadingStates.mark, true);
    final response = await OrdersController.markOrderAsInProgress(arg);
    _pageNotifier.updateLoadingButton(BtnLoadingStates.mark, false);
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

  void onReportIssue(BuildContext context) {}
}
