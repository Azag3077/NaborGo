import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../data/enums.dart';
import '../../../data/models/offer.dart';
import '../../../data/models/orders.dart';
import '../../../data/network/api_services/dispute.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/orders/customer/provider.dart';
import '../../../pages/orders/vendor/provider.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/navigation_bar_screen/provider.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../dispute/page.dart';
import '../../help_feed/community/provider.dart';
import '../../help_feed/my_responses/provider.dart';
import '../../helper_profile_preview/page.dart';
import '../../issue_report/page.dart';
import '../../order_details/providers.dart';
import '../../order_details/regular/customer/provider.dart';

final vendorPostOrderDetailsStateProvider =
    NotifierProviderFamily<_Notifier, _State, int>(_Notifier.new);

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

class _Notifier extends PostOrderDetailsBaseFamilyNotifier<_State, int> {
  @override
  _State build(int arg) {
    ref.onResume(_onResume);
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

  void onPostOffer(BuildContext context) => ref
      .read(navigationScreenProvider.notifier)
      .showOfferBottomSheet(context, arg, true);

  void onViewDisputeThread(BuildContext context, String orderId) =>
      pushNamed(context, DisputePage.routeName, arguments: (orderId, true));

  Future<void> onReportIssue(BuildContext context, String orderId) async {
    final didReport = await pushNamed(context, IssueReportPage.routeName,
        arguments: OrderDetailsRequest(id: orderId, isPost: true));

    if (didReport != true) return;

    /// Update the state of the orderDetails tied to this page.
    final userId = ref.read(userProfileProvider)!.id;
    final dispute = Dispute(
      createdById: userId,
      status: DisputeStatus.$Pending,
    );

    final mainPageProvider = customerPostDetailsFutureProvider(arg);
    final prevValue = ref.read(mainPageProvider).value!;
    final value = prevValue.copyWith(dispute: dispute);
    ref.read(mainPageProvider.notifier).updateState(value);

    if (ref.exists(customerOrdersPageProvider)) {
      final notifier = ref.read(customerOrdersPageProvider.notifier);
      notifier.updateDispute(orderId, dispute);
    }
  }

  Future<void> onMarkAsComplete(
    BuildContext context,
    String? orderId,
  ) async {
    if (orderId == null) return;

    showSpinnerDialog(context);
    final result = await OrdersController.completeOrder(arg.toString(), true);
    if (!context.mounted) return;
    pop(context);
    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    /// The request was success. Now update the state (status and statusDateChanged).
    /// TODO:: Implement [statusDateChanged]
    const status = RegularOrderStatus.$AwaitingPayment;
    final notifier1 = ref.read(communityTabProvider.notifier);
    final notifier2 = ref.read(myResponseTabProvider.notifier);
    final cOrderListProvider = customerOrdersPageProvider;
    final vOrderListProvider = vendorOrdersPageProvider;
    notifier1.updateStatus(arg, status);
    notifier2.updateStatus(arg, status);
    ref.read(cOrderListProvider.notifier).updateStatus(orderId, status);
    ref.read(vOrderListProvider.notifier).updateStatus(orderId, status);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    if (ref.exists(customerOrdersPageProvider)) {
      final notifier = ref.read(customerOrdersPageProvider.notifier);
      notifier.updateStatus(orderId, status);
    }
    if (ref.exists(vendorOrdersPageProvider)) {
      final notifier = ref.read(vendorOrdersPageProvider.notifier);
      notifier.updateStatus(orderId, status);
    }

    final mainPageProvider = customerPostDetailsFutureProvider(arg);
    final prevValue = ref.read(mainPageProvider).value!;
    final value = prevValue.copyWith(status: status);
    ref.read(mainPageProvider.notifier).updateState(value);
  }

  void onMoreOption(BuildContext context, Offer? offer, int postId) {
    final details = (offer ?? getPostDetailsFromCommunity);
    final notifier = ref.read(communityTabProvider.notifier);
    notifier.onMoreOption(context, details, false, true, postId: postId);
  }
  
  void onEditOffer(BuildContext context, Offer offer, int postId) {
    ref.read(navigationScreenProvider.notifier).showOfferBottomSheet(
      context, 
      postId, 
      true, 
      offer: offer,
    );
  }

  Future<void> onTapCustomerProfile(BuildContext context) async {
    final details = ref.read(customerPostDetailsFutureProvider(arg)).valueOrNull;
    if (details == null || details.customerUserId == null) {
      showSnackBar('Customer profile not available', SnackBarType.info);
      return;
    }

    showSpinnerDialog(context, canPop: false);

    try {
      final userProfile = await ServicesController.getUserProfile(details.customerUserId!);
      
      if (!context.mounted) return;
      pop(context);

      final helper = InterestedHelper(
        id: 0,
        name: details.customerName,
        photoFileUri: details.customerPhotoFileUri ?? '',
        distanceAwayInMetres: 0,
        neighborhood: details.customerAddress ?? '',
        response: null,
        price: 0.0,
        averageRating: userProfile['averageRating'] != null 
            ? (userProfile['averageRating'] as num).toDouble() 
            : details.customerAverageRating,
        reviewCount: null,
        completedJobCount: userProfile['completedJobCount'] ?? 0,
        userId: details.customerUserId!,
        createdOn: details.createdOn,
      );
      
      pushNamed(context, HelperProfilePreviewPage.routeName, arguments: helper);
    } catch (e) {
      if (!context.mounted) return;
      pop(context);
      showSnackBar('Failed to load customer profile', SnackBarType.error);
    }
  }
}
