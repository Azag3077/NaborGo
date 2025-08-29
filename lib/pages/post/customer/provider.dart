import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../components/webview.dart';
import '../../../data/enums.dart';
import '../../../data/models/offer.dart';
import '../../../data/models/orders.dart';
import '../../../data/network/api_services/customer_offer.dart';
import '../../../data/network/api_services/orders.dart';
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
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = state.copyWith(isLoadingSilently: false);
    });
  }

  // void azag() {
  //   switch (routedFrom) {
  //     case PostOrderDetailsRoutedFrom.community:
  //       final data = ref.watch(communityTabProvider).value!.data;
  //       // return data.singleWhere((e) => e.id == arg);
  //       // final item = notifier.getPostDetailsFromCommunity;
  //       final item = data.singleWhere((e) => e.id == postId);
  //       title = item.title;
  //       content = item.content;
  //       username = item.customerName;
  //       profileImage = item.customerPhotoFileUri;
  //       createdOn = item.createdOn;
  //       imageUrls = item.fileUris;
  //       status = item.status;
  //
  //     case PostOrderDetailsRoutedFrom.myOrMyPostResponse:
  //       final userprofile = ref.watch(userProfileProvider)!;
  //       final data = ref.watch(myPostTabProvider).value!.data;
  //       final item = data.singleWhere((e) => e.id == postId);
  //       username = userprofile.fullName;
  //       title = item.title;
  //       content = item.content;
  //       status = item.status;
  //       createdOn = item.createdOn;
  //       imageUrls = item.fileUris;
  //       imageGridIsExpanded = item.offersCount > 0 && item.status.isPending
  //           ? !state.imageGridIsExpanded
  //           : state.imageGridIsExpanded;
  //
  //     case PostOrderDetailsRoutedFrom.myOrders:
  //       final item = notifier.getPostOrderFromOrderTabView();
  //       username = item.otherPartyName;
  //       profileImage = item.otherPartyPhotoFileUri;
  //       price = item.price;
  //       title = item.serviceAction;
  //       createdOn = item.createdOn;
  //       status = item.status;
  //     // dispute = item.extraDetails?.dispute;
  //
  //     case PostOrderDetailsRoutedFrom.notification:
  //     case PostOrderDetailsRoutedFrom.id:
  //       if (object == null) {
  //         final provider = vendorPostDetailsByIdFutureProvider;
  //         final asyncValue = ref.watch(provider(postId));
  //         onRefresh = () => ref.refresh(provider(postId).future);
  //
  //         if (asyncValue.isLoading) {
  //           return Scaffold(
  //             appBar: AppBar(title: const Text('Task Details')),
  //             body: Center(
  //               child: CircularProgressIndicator(
  //                 color: epicBlue,
  //                 strokeCap: StrokeCap.round,
  //                 backgroundColor:
  //                     Theme.of(context).colorScheme.primaryContainer,
  //               ),
  //             ),
  //           );
  //         }
  //
  //         if (asyncValue.hasError) {
  //           return Scaffold(
  //             appBar: AppBar(title: const Text('Task Details')),
  //             body: Padding(
  //               padding: EdgeInsets.only(top: 100.0.h),
  //               child: NetworkErrorWidget(
  //                 error: asyncValue.error!,
  //                 stackTrace: asyncValue.stackTrace!,
  //                 actionCallback: onRefresh,
  //               ),
  //             ),
  //           );
  //         }
  //
  //         final details = asyncValue.value!;
  //         isLoading = asyncValue.isLoading;
  //         // id = details.id;
  //         // userId = details.userId;
  //         // postId = details.postId;
  //         title = details.title;
  //         content = details.content;
  //         username = details.customerName;
  //         profileImage = details.customerPhotoFileUri;
  //         // distanceAwayInMetres = details.distanceAwayInMetres;
  //         createdOn = details.createdOn;
  //         imageUrls = details.fileUris;
  //         // hasSubmittedOffer = details.hasSubmittedOffer;
  //         status = details.status;
  //       } else if (object is RegularOrder) {
  //         final passed = object as RegularOrder;
  //         final dto = OrderDetailsRequest(id: passed.id, isPost: true);
  //
  //         final asyncValue =
  //             ref.watch(customerPostOrderDetailsFutureProvider(dto.id));
  //         onRefresh = () => ref
  //             .refresh(customerPostOrderDetailsFutureProvider(dto.id).future);
  //
  //         if (asyncValue.isLoading) {
  //           return Scaffold(
  //             appBar: AppBar(title: const Text('Order Details')),
  //             body: Center(
  //               child: CircularProgressIndicator(
  //                 color: epicBlue,
  //                 strokeCap: StrokeCap.round,
  //                 backgroundColor:
  //                     Theme.of(context).colorScheme.primaryContainer,
  //               ),
  //             ),
  //           );
  //         }
  //
  //         if (asyncValue.hasError) {
  //           return Scaffold(
  //             appBar: AppBar(title: const Text('Order Details')),
  //             body: Padding(
  //               padding: const EdgeInsets.only(top: 100.0),
  //               child: NetworkErrorWidget(
  //                 error: asyncValue.error!,
  //                 stackTrace: asyncValue.stackTrace!,
  //                 actionCallback: onRefresh,
  //               ),
  //             ),
  //           );
  //         }
  //
  //         final fetched = asyncValue.value!;
  //         title = fetched.serviceAction;
  //         status = fetched.status;
  //         username = fetched.otherPartyName;
  //         profileImage = fetched.otherPartyPhotoFileUri;
  //         price = fetched.price;
  //         createdOn = fetched.createdOn;
  //         // dispute = fetched.extraDetails?.dispute;
  //         // acceptedDate = fetched.extraDetails?.acceptedDate;
  //         // hasReviewed = fetched.extraDetails?.hasReviewed;
  //       } else {
  //         final passed = object as PostDetails;
  //         title = passed.title;
  //         content = passed.content;
  //         status = RegularOrderStatus.$Pending;
  //         username = passed.customerName;
  //         profileImage = passed.customerPhotoFileUri;
  //         createdOn = passed.createdOn;
  //         imageUrls = passed.fileUris;
  //       }
  //   }
  //
  //   switch (status) {
  //     case RegularOrderStatus.$Available:
  //     case RegularOrderStatus.$Pending:
  //       if (status.isPending) {
  //         ref.invalidate(postOffersFutureProvider(postId));
  //       } else {
  //         ref.invalidate(postAddressAndFilesFutureProvider(postId));
  //       }
  //
  //     case RegularOrderStatus.$PendingStartConfirmation:
  //     case RegularOrderStatus.$Started:
  //     case RegularOrderStatus.$Rejected:
  //     case RegularOrderStatus.$Cancelled:
  //     case RegularOrderStatus.$Active:
  //     case RegularOrderStatus.$Accepted:
  //     case RegularOrderStatus.$AwaitingPayment:
  //     case RegularOrderStatus.$Completed:
  //     case RegularOrderStatus.$Created:
  //       ref.invalidate(vendorPostDetailsFutureProvider(postId));
  //
  //     default:
  //       break;
  //   }
  // }

  void updateState({
    required PostOrderDetailsRoutedFrom routedFrom,
    required int postId,
    required RegularOrderStatus status,
    Object? object,
  }) {
    final provider = customerPostOrderDetailsStateProvider(postId);
    final notifier = ref.read(provider.notifier);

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

  Future<void> onReportIssue(
    BuildContext context,
    String orderId,
    RefreshCallback refreshCallback,
  ) async {
    final didReport = await pushNamed(context, IssueReportPage.routeName,
        arguments: OrderDetailsRequest(id: orderId, isPost: true));

    if (didReport == true) refreshCallback.call();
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
