import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../components/webview.dart';
import '../../../data/enums.dart';
import '../../../data/models/offer.dart';
import '../../../data/models/orders.dart';
import '../../../data/network/api_services/customer_offer.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../data/network/storage/storage.dart';
import '../../../routers/router.dart';
import '../../../screens/navigation_bar_screen/provider.dart';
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
import '../../orders/customer/provider.dart';
import '../../post_and_regular_order_details/page.dart';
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
      ref.invalidate(communityTabProvider);
      ref.invalidate(myPostTabProvider);
      ref.invalidate(postOffersFutureProvider(arg));
      ref.invalidate(postAddressAndFilesFutureProvider(arg));
      ref.invalidate(vendorPostDetailsByIdFutureProvider(arg));
      ref.invalidate(vendorPostDetailsFutureProvider(arg));
      ref.invalidate(customerPostDetailsFutureProvider(arg));
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = state.copyWith(isLoadingSilently: false);
    });
  }

  void updateState({
    required PostOrderDetailsRoutedFrom routedFrom,
    required int postId,
    required RegularOrderStatus status,
    Object? object,
  }) {
    // final provider = customerPostOrderDetailsStateProvider(postId);
    // final notifier = ref.read(provider.notifier);

    switch (routedFrom) {
      case PostOrderDetailsRoutedFrom.community:
        ref.invalidate(communityTabProvider);

      case PostOrderDetailsRoutedFrom.myOrMyPostResponse:
        ref.invalidate(myPostTabProvider);

      case PostOrderDetailsRoutedFrom.myOrders:
      // final item = notifier.getPostOrderFromOrderTabView();
      // return AzagDart(regularOrder: item);

      case PostOrderDetailsRoutedFrom.notification:
      case PostOrderDetailsRoutedFrom.id:
        if (object == null) {
          ref.invalidate(vendorPostDetailsByIdFutureProvider(postId));
        } else if (object is RegularOrder) {
          final dto = OrderDetailsRequest(id: object.id, isPost: true);
          ref.invalidate(customerPostOrderDetailsFutureProvider(dto.id));
        } else {
          // return AzagDart(postDetails: object as PostDetails);
        }
    }

    switch (status) {
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Pending:
        if (status.isPending) {
          ref.invalidate(postOffersFutureProvider(postId));
        } else {
          ref.invalidate(postAddressAndFilesFutureProvider(postId));
        }

      case RegularOrderStatus.$PendingStartConfirmation:
      case RegularOrderStatus.$Started:
      case RegularOrderStatus.$Rejected:
      case RegularOrderStatus.$Cancelled:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Accepted:
      case RegularOrderStatus.$AwaitingPayment:
      case RegularOrderStatus.$Completed:
      case RegularOrderStatus.$Created:
        ref.invalidate(vendorPostDetailsFutureProvider(postId));

      default:
        break;
    }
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

  Future<void> onOfferProfile(BuildContext context, InterestedHelper offer) async {
    final result = await pushNamed(context, HelperProfilePreviewPage.routeName, arguments: offer);
    
    // If user was blocked, refresh the feed
    if (result == true && context.mounted) {
      ref.invalidate(customerPostDetailsFutureProvider(arg));
    }
  }

  Future<void> onTapPosterProfile(BuildContext context, String posterUserId, String posterName) async {
    showSpinnerDialog(context, canPop: false);

    try {
      final userProfile = await ServicesController.getUserProfile(posterUserId);
      
      if (!context.mounted) return;
      pop(context);

      final helper = InterestedHelper(
        id: 0,
        name: posterName,
        photoFileUri: userProfile['photoFileUri'] ?? '',
        distanceAwayInMetres: 0,
        neighborhood: userProfile['address'] ?? '',
        response: null,
        price: 0.0,
        averageRating: userProfile['averageRating'] != null 
            ? (userProfile['averageRating'] as num).toDouble() 
            : 0.0,
        reviewCount: null,
        completedJobCount: userProfile['completedJobCount'] ?? 0,
        userId: posterUserId,
        createdOn: DateTime.now(),
      );
      
      final result = await pushNamed(context, HelperProfilePreviewPage.routeName, arguments: helper);
      
      // If user was blocked, refresh the feed
      if (result == true && context.mounted) {
        ref.invalidate(customerPostDetailsFutureProvider(arg));
      }
    } catch (e) {
      if (!context.mounted) return;
      pop(context);
      showSnackBar('Failed to load profile', SnackBarType.error);
    }
  }

  Future<void> onTapHelperProfile(BuildContext context) async {
    final details = ref.read(vendorPostDetailsFutureProvider(arg)).valueOrNull;
    if (details == null || details.vendorUserId == null) {
      showSnackBar('Helper profile not available', SnackBarType.info);
      return;
    }

    showSpinnerDialog(context, canPop: false);

    try {
      final userProfile = await ServicesController.getUserProfile(details.vendorUserId!);
      
      if (!context.mounted) return;
      pop(context);

      final helper = InterestedHelper(
        id: 0,
        name: details.vendorName,
        photoFileUri: details.vendorPhotoFileUri ?? '',
        distanceAwayInMetres: 0,
        neighborhood: details.customerAddress ?? '',
        response: null,
        price: details.price?.toDouble() ?? 0.0,
        averageRating: userProfile['averageRating'] != null 
            ? (userProfile['averageRating'] as num).toDouble() 
            : details.vendorAverageRating,
        reviewCount: null,
        completedJobCount: userProfile['completedJobCount'] ?? 0,
        userId: details.vendorUserId!,
        createdOn: details.createdOn,
      );
      
      final result = await pushNamed(context, HelperProfilePreviewPage.routeName, arguments: helper);
      
      // If user was blocked, refresh the feed
      if (result == true && context.mounted) {
        ref.invalidate(vendorPostDetailsFutureProvider(arg));
      }
    } catch (e) {
      if (!context.mounted) return;
      pop(context);
      showSnackBar('Failed to load helper profile', SnackBarType.error);
    }
  }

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
      ref.read(communityTabProvider.notifier).removeSingle(arg);
    }
  }

  Future<void> onReportIssue(
    BuildContext context,
    String orderId,
    RefreshCallback refreshCallback,
  ) async {
    final didReport = await pushNamed(context, IssueReportPage.routeName,
        arguments: OrderDetailsRequest(id: orderId, isPost: true));

    if (didReport == true) refreshCallback.call();
  }

  Future<void> onMakePayment(
    BuildContext context,
    RefreshCallback refreshCallback,
  ) async {
    showSpinnerDialog(context);
    final result = await OrdersController.generatePostOrderPaymentLink(arg);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      // Match regular-order behavior: backend indicates payment already completed
      if (result.error!.errorType?.toLowerCase() == 'needsfurtheraction') {
        ref.read(myPostTabProvider.notifier).onRefresh();
        ref.read(customerOrdersPageProvider.notifier).onRefresh();
        ref.invalidate(pendingActionsProvider);
        refreshCallback.call();
        return;
      }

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
      uniqueReference: queryParams['paymentReference'],
    );

    if (result1.hasError) {
      if (result1.error?.errorType?.toLowerCase() == 'needsfurtheraction') {
        ref.read(myPostTabProvider.notifier).onRefresh();
        ref.read(customerOrdersPageProvider.notifier).onRefresh();
        ref.invalidate(pendingActionsProvider);
        refreshCallback.call();
        return;
      }

      return showSnackBar(result1.error!.message, SnackBarType.error);
    }

    ref.read(myPostTabProvider.notifier).onRefresh();
    showSnackBar(
      result1.data!.status.label,
      SnackBarType.success,
    );
    const status = RegularOrderStatus.$Completed;
    ref.read(myPostTabProvider.notifier).updateStatus(arg, status);
    ref.read(customerOrdersPageProvider.notifier).onRefresh();
    
    // Invalidate pending actions to refresh home screen
    ref.invalidate(pendingActionsProvider);
    
    refreshCallback.call();
  }

  Future<void> onReviewOrder(
    BuildContext context,
    String orderId,
    RefreshCallback refreshCallback,
  ) async {
    final result = await pushNamed(
      context,
      RateVendorPage.routeName,
      arguments: (orderId, false),
    );

    if (result == true && context.mounted) {
      showSnackBar(
        'Review sent successfully',
        SnackBarType.success,
      );

      refreshCallback.call();
    }
  }

  void onViewDisputeThread(BuildContext context, String orderId) =>
      pushNamed(context, DisputePage.routeName, arguments: (orderId, true));
}
