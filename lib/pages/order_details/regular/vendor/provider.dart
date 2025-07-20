import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/network/api_services/dispute.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/navigation_bar_screen/provider.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../../../screens/orders_screen/vendor/provider.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../dispute/page.dart';
import '../../../help_feed/community/provider.dart';
import '../../../help_feed/my_responses/provider.dart';
import '../../../issue_report/page.dart';
import '../../../order_details/providers.dart';
import '../../../order_details/regular/customer/provider.dart';

final vendorRegularOrderDetailsPageProvider =
NotifierProviderFamily<_Notifier, _State, String>(_Notifier.new);

class _State {
  const _State({
    this.isLoadingSilently = false,
    this.imageGridIsExpanded = true,
  });

  final bool isLoadingSilently;
  final bool imageGridIsExpanded;

  _State copyWith({
    bool? isLoadingSilently,
    bool? imageGridIsExpanded,
  }) {
    return _State(
      isLoadingSilently: isLoadingSilently ?? this.isLoadingSilently,
      imageGridIsExpanded: imageGridIsExpanded ?? this.imageGridIsExpanded,
    );
  }
}

class _Notifier extends PostOrderDetailsBaseFamilyNotifier<_State, String> {
  @override
  _State build(String arg) {
    ref.onResume(_onResume);

    OrdersController.getVendorOrderDetails(arg);
    return const _State();
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      state = state.copyWith(isLoadingSilently: true);
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = state.copyWith(isLoadingSilently: false);
    });
  }

  void toggleImageGridExpansion() =>
      state = state.copyWith(imageGridIsExpanded: !state.imageGridIsExpanded);

  // void onPostOffer(BuildContext context) => ref
  //     .read(navigationScreenProvider.notifier)
  //     .showOfferBottomSheet(context, arg);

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
}
