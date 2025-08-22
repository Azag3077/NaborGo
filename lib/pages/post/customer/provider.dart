import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../components/webview.dart';
import '../../../data/enums.dart';
import '../../../data/models/offer.dart';
import '../../../data/network/api_services/customer_offer.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/storage/storage.dart';
import '../../../routers/router.dart';
import '../../../screens/navigation_bar_screen/provider.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../dispute/page.dart';
import '../../help_feed/community/provider.dart';
import '../../help_feed/my_post/provider.dart';
import '../../helper_profile_preview/page.dart';
import '../../issue_report/page.dart';
import '../../order_details/components/modals.dart';
import '../../order_details/providers.dart';
import '../../order_details/regular/customer/provider.dart';
import '../../rate_vendor/page.dart';

final customerPostOrderDetailsStateProvider =
    NotifierProviderFamily<_Notifier, _State, int>(_Notifier.new);

class _State {
  const _State({
    this.isLoadingSilently = false,
    this.expandBottomSheet = true,
    this.selectedOfferId,
    this.isAcceptingOffer,
    this.imageGridIsExpanded = true,
  });

  final bool isLoadingSilently;
  final bool expandBottomSheet;
  final int? selectedOfferId;
  final bool? isAcceptingOffer;
  final bool imageGridIsExpanded;

  _State copyWith({
    bool? isLoadingSilently,
    bool? expandBottomSheet,
    int? selectedOfferId,
    bool? isAcceptingOffer,
    bool? imageGridIsExpanded,
    bool clearOffer = false,
  }) {
    return _State(
      isLoadingSilently: isLoadingSilently ?? this.isLoadingSilently,
      expandBottomSheet: expandBottomSheet ?? this.expandBottomSheet,
      imageGridIsExpanded: imageGridIsExpanded ?? this.imageGridIsExpanded,
      selectedOfferId:
          clearOffer ? null : selectedOfferId ?? this.selectedOfferId,
      isAcceptingOffer:
          clearOffer ? null : isAcceptingOffer ?? this.isAcceptingOffer,
    );
  }
}

class _Notifier extends PostOrderDetailsBaseFamilyNotifier<_State, int> {
  @override
  _State build(int arg) {
    ref.onResume(_onResume);

    _makeFakeCall();
    return const _State();
  }

  Future<void> _makeFakeCall() async {
    await Future.delayed(const Duration(seconds: 2));
    // toggleImageGridExpansion();
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      state = state.copyWith(isLoadingSilently: true);
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = state.copyWith(isLoadingSilently: false);
    });
  }

  void toggleExpandButton() =>
      state = state.copyWith(expandBottomSheet: !state.expandBottomSheet);

  void toggleImageGridExpansion() =>
      state = state.copyWith(imageGridIsExpanded: !state.imageGridIsExpanded);

  void onMoreOption(BuildContext context) => ref
      .read(communityTabProvider.notifier)
      .onMoreOption(context, getPostDetailsFromCommunity, true, true);

  void onEdit(BuildContext context) {
    final details = getPostDetailsFromCommunity;

    final notifier = ref.read(navigationScreenProvider.notifier);
    notifier.showPostBottomSheet(
      context,
      id: details.id,
      title: details.title,
      content: details.content,
      fileUris: details.fileUris,
    );
  }

  void azag() {
  }

  void onOfferProfile(BuildContext context, InterestedHelper offer) =>
      pushNamed(context, HelperProfilePreviewPage.routeName, arguments: offer);

  Future<void> onIgnoreOffer(BuildContext context, int offerId) async {
    final userId = ref.read(userProfileProvider)!.id;
    final ignoreOfferKey = 'IgnoreOfferKeysAs-$userId';
    final skipDialog = await AppStorage.getBool(ignoreOfferKey);

    if (!context.mounted) return;

    if (!skipDialog) {
      final result = await showModalBottomSheet<(bool, bool)?>(
        context: context,
        showDragHandle: true,
        builder: (_) => IgnoreAlertModal(),
      );

      if (result == null) return;

      final (shouldIgnore, skipDialog) = result;

      if (skipDialog) AppStorage.updateBool(ignoreOfferKey, true);

      if (!shouldIgnore) return;
    }

    state = state.copyWith(selectedOfferId: offerId, isAcceptingOffer: false);
    final result = await CustomerOfferController.ignoreCustomerOffer(offerId);
    state = state.copyWith(clearOffer: true);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    ref.invalidate(postOffersFutureProvider(arg));
  }

  Future<void> onAcceptOffer(BuildContext context, int offerId) async {
    if (state.isAcceptingOffer == true) {
      return showSnackBar('You can\'t accepting another offer');
    }

    final canAccept = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const AcceptAlertModal(),
    );

    if (canAccept != true) return;

    state = state.copyWith(selectedOfferId: offerId, isAcceptingOffer: true);
    final result = await CustomerOfferController.acceptCustomerOffer(offerId);
    state = state.copyWith(clearOffer: true);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    if (!context.mounted) return;

    showSnackBar(
      'Request accepted!',
      SnackBarType.success,
    );

    const status = RegularOrderStatus.$Accepted;
    if (ref.exists(myPostTabProvider)) {
      ref.read(myPostTabProvider.notifier).updateStatus(arg, status);
    }
    if (ref.exists(communityTabProvider)) {
      ref.read(communityTabProvider.notifier).updateStatus(arg, status);
    }
  }

  Future<void> onReportIssue(BuildContext context, String orderId) async {
    final didReport = await pushNamed(context, IssueReportPage.routeName,
        arguments: OrderDetailsRequest(id: orderId, isPost: true));

    /* if (didReport == true) {
      /// Update the state of the orderDetails tied to this page.
      final orderDetails = state.value!;
      final extraDetails = orderDetails.extraDetails!;
      final value = orderDetails.copyWith(
        extraDetails: extraDetails.copyWith(
          dispute: const Dispute(
            status: DisputeStatus.$Pending,
          ),
        ),
      );
      state = AsyncData(value);

      /// Find and update orderDetails (if exists)
      /// from the 'ALL' and 'Active' tab.
      for (var tab in [null, OrderTab.$Active]) {
        if (!ref.exists(customerOrdersPageProvider(tab))) continue;
        final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
        notifier.updateSingle(value);
      }
    } */
  }

  Future<void> onMakePayment(BuildContext context) async {
    showSpinnerDialog(context);
    final result = await OrdersController.generatePostOrderPaymentLink(arg);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    final queryParams = await pushNamed(
      context,
      WebViewPage.routeName,
      arguments: result.data!,
    );

    if (queryParams is! Map) return;

    final result1 = await OrdersController.verifyTransactions(
      transactionId: queryParams['transaction_id'],
      uniqueReference: queryParams['tx_ref'],
    );

    if (result.hasError) {
      return showSnackBar(result1.error!.message, SnackBarType.error);
    }

    ref.read(myPostTabProvider.notifier).onRefresh();
    showSnackBar(
      result1.data!.status.label,
      SnackBarType.success,
    );
    const status = RegularOrderStatus.$Completed;
    ref.read(myPostTabProvider.notifier).updateStatus(arg, status);
  }

  void onReviewOrder(BuildContext context, String orderId) =>
      pushNamed(context, RateVendorPage.routeName, arguments: (orderId, false));

  void onViewDisputeThread(BuildContext context, String orderId) =>
      pushNamed(context, DisputePage.routeName, arguments: (orderId, true));

  void openUserAddressOnMap(String address) => openAddressOnMap(address);
}
