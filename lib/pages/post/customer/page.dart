import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/application_error_widget.dart';
import '../../../components/network_error_widget.dart';
import '../../../constants/color_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/feed.dart';
import '../../../data/models/offer.dart';
import '../../../data/models/orders.dart';
import '../../../utils/providers.dart';
import '../../order_details/providers.dart';
import '../../order_details/regular/customer/provider.dart';
import '../../post_and_regular_order_details/page.dart';
import '../main_page.dart';
import 'provider.dart';

class CustomerPostDetailsPage extends ConsumerWidget {
  const CustomerPostDetailsPage({
    super.key,
    required this.postId,
    required this.routedFrom,
    this.orderTab,
    this.object,
  });

  final int postId;
  final OrderTab? orderTab;
  final PostOrderDetailsRoutedFrom routedFrom;
  final Object? object;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? orderId;
    String username;
    String? profileImage;
    DateTime createdOn;
    RegularOrderStatus status;
    String title;
    String? content;
    String? address;
    String? reference;
    double? averageRating;
    Dispute? dispute;
    List<String>? imageUrls;
    List<InterestedHelper>? interestedHelpers;
    num? price;
    DateTime? acceptedDate;
    RefreshCallback onRefresh;
    bool isLoading;
    bool imageGridIsExpanded;
    bool? expandBottomSheet;
    bool showInterestedHelpers = false;
    bool? hasReviewed;

    final provider = customerPostOrderDetailsStateProvider(postId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    imageGridIsExpanded = state.imageGridIsExpanded;

    switch (routedFrom) {
      case PostOrderDetailsRoutedFrom.community:
        final item = notifier.getPostDetailsFromCommunity;
        title = item.title;
        content = item.content;
        username = item.customerName;
        profileImage = item.customerPhotoFileUri;
        createdOn = item.createdOn;
        imageUrls = item.fileUris;
        status = item.status;

        if (object == null) {
          final provider = vendorPostDetailsByIdFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          if (asyncValue.isLoading) {
            return Scaffold(
              appBar: AppBar(title: const Text('Task Details')),
              body: Center(
                child: CircularProgressIndicator(
                  color: epicBlue,
                  strokeCap: StrokeCap.round,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
            );
          }

          if (asyncValue.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Task Details')),
              body: Padding(
                padding: EdgeInsets.only(top: 100.0.h),
                child: NetworkErrorWidget(
                  error: asyncValue.error!,
                  stackTrace: asyncValue.stackTrace!,
                  actionCallback: onRefresh,
                ),
              ),
            );
          }

          final details = asyncValue.value!;
          isLoading = asyncValue.isLoading;
          // id = details.id;
          // userId = details.userId;
          // postId = details.postId;
          title = details.title;
          content = details.content;
          username = details.customerName;
          profileImage = details.customerPhotoFileUri;
          // distanceAwayInMetres = details.distanceAwayInMetres;
          createdOn = details.createdOn;
          imageUrls = details.fileUris;
          // hasSubmittedOffer = details.hasSubmittedOffer;
          status = details.status;
        }

      case PostOrderDetailsRoutedFrom.myOrMyPostResponse:
        final userprofile = ref.watch(userProfileProvider)!;
        final item = notifier.getPostDetailsFromMyPost;
        username = userprofile.fullName;
        title = item.title;
        content = item.content;
        status = item.status;
        createdOn = item.createdOn;
        imageUrls = item.fileUris;
        imageGridIsExpanded = item.offersCount > 0 && item.status.isPending
            ? !state.imageGridIsExpanded
            : state.imageGridIsExpanded;

      case PostOrderDetailsRoutedFrom.myOrders:
        final item = notifier.getPostOrderFromOrderTabView(orderTab!);
        username = item.otherPartyName;
        profileImage = item.otherPartyPhotoFileUri;
        price = item.price;
        title = item.serviceAction;
        createdOn = item.createdOn;
        status = item.status;
      // dispute = item.extraDetails?.dispute;

      case PostOrderDetailsRoutedFrom.notification:
      case PostOrderDetailsRoutedFrom.id:
        if (object == null) {
          final provider = vendorPostDetailsByIdFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          if (asyncValue.isLoading) {
            return Scaffold(
              appBar: AppBar(title: const Text('Task Details')),
              body: Center(
                child: CircularProgressIndicator(
                  color: epicBlue,
                  strokeCap: StrokeCap.round,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
            );
          }

          if (asyncValue.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Task Details')),
              body: Padding(
                padding: EdgeInsets.only(top: 100.0.h),
                child: NetworkErrorWidget(
                  error: asyncValue.error!,
                  stackTrace: asyncValue.stackTrace!,
                  actionCallback: onRefresh,
                ),
              ),
            );
          }

          final details = asyncValue.value!;
          isLoading = asyncValue.isLoading;
          // id = details.id;
          // userId = details.userId;
          // postId = details.postId;
          title = details.title;
          content = details.content;
          username = details.customerName;
          profileImage = details.customerPhotoFileUri;
          // distanceAwayInMetres = details.distanceAwayInMetres;
          createdOn = details.createdOn;
          imageUrls = details.fileUris;
          // hasSubmittedOffer = details.hasSubmittedOffer;
          status = details.status;
        } else if (object is RegularOrder) {
          final passed = object as RegularOrder;
          final dto = OrderDetailsRequest(id: passed.id, isPost: true);

          final asyncValue =
              ref.watch(customerPostOrderDetailsFutureProvider(dto.id));
          onRefresh = () => ref
              .refresh(customerPostOrderDetailsFutureProvider(dto.id).future);

          if (asyncValue.isLoading) {
            return Scaffold(
              appBar: AppBar(title: const Text('Order Details')),
              body: Center(
                child: CircularProgressIndicator(
                  color: epicBlue,
                  strokeCap: StrokeCap.round,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
            );
          }

          if (asyncValue.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Order Details')),
              body: Padding(
                padding: const EdgeInsets.only(top: 100.0),
                child: NetworkErrorWidget(
                  error: asyncValue.error!,
                  stackTrace: asyncValue.stackTrace!,
                  actionCallback: onRefresh,
                ),
              ),
            );
          }

          final fetched = asyncValue.value!;
          title = fetched.serviceAction;
          status = fetched.status;
          username = fetched.otherPartyName;
          profileImage = fetched.otherPartyPhotoFileUri;
          price = fetched.price;
          createdOn = fetched.createdOn;
          // dispute = fetched.extraDetails?.dispute;
          // acceptedDate = fetched.extraDetails?.acceptedDate;
          // hasReviewed = fetched.extraDetails?.hasReviewed;
        } else {
          final passed = object as PostDetails;
          title = passed.title;
          content = passed.content;
          status = RegularOrderStatus.$Pending;
          username = passed.customerName;
          profileImage = passed.customerPhotoFileUri;
          createdOn = passed.createdOn;
          imageUrls = passed.fileUris;
        }
    }

    switch (status) {
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Pending:
        if (status.isPending) {
          final provider = postOffersFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          isLoading = asyncValue.isLoading;
          address = asyncValue.valueOrNull?.neighborhood ?? address;
          interestedHelpers = asyncValue.valueOrNull?.interestedHelpers;
          expandBottomSheet = state.expandBottomSheet;
          showInterestedHelpers = true;
          imageGridIsExpanded = interestedHelpers == null
              ? imageGridIsExpanded
              : interestedHelpers.isEmpty
                  ? state.imageGridIsExpanded
                  : !state.imageGridIsExpanded;
        } else {
          final provider = postAddressAndFilesFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          isLoading = asyncValue.isLoading;
          address = asyncValue.valueOrNull?.customerAddress ?? address;
          imageUrls = asyncValue.valueOrNull?.fileUris ?? imageUrls;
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
        final provider = vendorPostDetailsFutureProvider;
        final asyncValue = ref.watch(provider(postId));
        onRefresh = () => ref.refresh(provider(postId).future);

        final details = asyncValue.valueOrNull;
        isLoading = asyncValue.isLoading;

        orderId = details?.id;
        username = details?.vendorName ?? username;
        profileImage = details?.vendorPhotoFileUri ?? profileImage;
        content = details?.content != null ? details?.content! : content;
        averageRating = details?.vendorAverageRating ?? averageRating;
        address = details?.customerAddress ?? address;
        createdOn = details?.createdOn ?? createdOn;
        acceptedDate = details?.acceptedDate;
        // completedDate = details?.completedDate;
        status = details?.status ?? status;
        price = details?.price;
        hasReviewed = details?.hasReviewed;
        // statusDateChanged = details?.statusDateChanged;
        reference = details?.reference;
        dispute = details?.dispute ?? dispute;
      default:
        return const ApplicationErrorWidget();
    }

    return MainDetailsPage(
      profileImage: profileImage,
      username: username,
      createdOn: createdOn,
      status: status,
      title: title,
      content: content,
      address: address,
      averageRating: averageRating,
      dispute: dispute,
      imageUrls: imageUrls,
      hasReviewed: hasReviewed,
      orderId: orderId,
      // Will be null if still a post and yet to become an order.

      /// For customers with pending status
      interestedHelpers: interestedHelpers,
      showInterestedHelpers: showInterestedHelpers,
      selectedOfferId: state.selectedOfferId,
      isAcceptingOffer: state.isAcceptingOffer,
      onAcceptOffer: (offerId) => notifier.onAcceptOffer(context, offerId),
      onIgnoreOffer: (offerId) => notifier.onIgnoreOffer(context, offerId),
      onOfferProfile: (offer) => notifier.onOfferProfile(context, offer),

      price: price,
      acceptedDate: acceptedDate,
      onRefresh: onRefresh,
      expandBottomSheet: expandBottomSheet,
      isLoading: isLoading,
      isCurrentUserCustomer: true,
      isLoadingSilently: state.isLoadingSilently,
      imageGridIsExpanded: imageGridIsExpanded,
      toggleImageGridExpansion: notifier.toggleImageGridExpansion,
      onChatUser: () =>
          notifier.onChatUser(context, orderId!, username, profileImage),
      onCallUser: () => notifier.onCallUser(context, username),
      onReportIssue: () => notifier.onReportIssue(context, orderId!),
      onMakePayment: () => notifier.onMakePayment(context),
      onReviewOrder: () => notifier.onReviewOrder(context, orderId!),
      onViewDisputeThread: () =>
          notifier.onViewDisputeThread(context, orderId!),
      onEdit: () => notifier.onEdit(context),
      onMoreOption: () => notifier.onMoreOption(context),
      reference: reference?.split('-').first,
    );
  }
}
