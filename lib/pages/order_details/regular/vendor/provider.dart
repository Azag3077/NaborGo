import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/vendor_orders.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../screens/chat/chat_screen_args.dart';
import '../../../dispute/page.dart';
import '../../../post_and_regular_order_details/providers.dart';
import '../customer/unread_chat_count_notifier.dart';

final vendorRegularOrderDetailsPageProvider =
    AsyncNotifierProviderFamily<_Notifier, VendorOrderDetails, String>(
        _Notifier.new);

class _Notifier extends FamilyAsyncNotifier<VendorOrderDetails, String> {
  @override
  FutureOr<VendorOrderDetails> build(String orderId) async {
    ref.onCancel(_onCancel);
    ref.onResume(_onResume);
    return await _fetchData();
  }

  Future<VendorOrderDetails> _fetchData() async =>
      await OrdersController.getVendorOrderDetails(arg);

  void _onCancel() {
    final provider = orderDetailsPageStateProvider(arg);
    final pageNotifier = ref.read(provider.notifier);
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => pageNotifier.copyWith(isSilentlyReloading: true));
  }

  Future<void> _onResume() async {
    final provider = orderDetailsPageStateProvider(arg);
    final pageNotifier = ref.read(provider.notifier);
    state = await AsyncValue.guard(_fetchData);
    pageNotifier.copyWith(isSilentlyReloading: false);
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
}
