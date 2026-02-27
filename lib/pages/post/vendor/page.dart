import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/enums.dart';
import '../../../data/models/offer.dart';
import '../../../data/models/orders.dart';
import '../../order_details/providers.dart';
import '../../post_and_regular_order_details/page.dart';
import '../main_page.dart';
import 'provider.dart';

class VendorPostDetailsPage extends ConsumerWidget {
  const VendorPostDetailsPage({
    super.key,
    required this.postId,
    required this.routedFrom,
    this.object,
  });

  final int postId;
  final PostOrderDetailsRoutedFrom routedFrom;
  final Object? object;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? orderId;
    String? profileImage;
    String? posterUserId;
    String username;
    DateTime createdOn;
    num? distance;
    RegularOrderStatus status;
    String title;
    String? content;
    String? address;
    String? reference;
    double? averageRating;
    Dispute? dispute;
    List<String>? imageUrls;
    Offer? offer;
    num? price;
    DateTime? acceptedDate;
    RefreshCallback onRefresh = () async {};
    bool isLoading = false;
    bool? expandBottomSheet;
    String? statusMessage;
    bool skipSecondSwitch = false; // Flag to skip redundant fetching

    final provider = vendorPostOrderDetailsStateProvider(postId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    switch (routedFrom) {
      case PostOrderDetailsRoutedFrom.community:
        final item = notifier.getPostDetailsFromCommunity;
        title = item.title;
        content = item.content;
        username = item.customerName;
        profileImage = item.customerPhotoFileUri;
        posterUserId = item.userId;
        distance = item.distanceAwayInMetres;
        createdOn = item.createdOn;
        imageUrls = item.fileUris;
        status = item.status;

      case PostOrderDetailsRoutedFrom.myOrMyPostResponse:
        final item = notifier.getPostDetailsFromMyResponse;
        username = item.posterName;
        profileImage = item.posterPhotoFileUri;
        title = item.postTitle;
        content = item.postContent;
        createdOn = item.postCreatedOn;
        price = item.price;
        status = item.status;

      case PostOrderDetailsRoutedFrom.myOrders:
        final item = notifier.getPostOrderFromOrderTabView();
        username = item.otherPartyName;
        profileImage = item.otherPartyPhotoFileUri;
        price = item.price;
        title = item.serviceAction;
        createdOn = item.createdOn;
        status = item.status;
        orderId = item.id;

      case PostOrderDetailsRoutedFrom.notification:
      case PostOrderDetailsRoutedFrom.id:
        // For notifications (including pending action banner) and direct ID navigation,
        // fetch the order details directly since these are for orders that need action
        final orderProvider = customerPostDetailsFutureProvider;
        final orderAsyncValue = ref.watch(orderProvider(postId));

        final orderDetails = orderAsyncValue.valueOrNull;
        orderId = orderDetails?.id;
        isLoading = orderAsyncValue.isLoading;
        address = orderDetails?.customerAddress;
        imageUrls = orderDetails?.fileUris ?? [];
        username = orderDetails?.customerName ?? '';
        profileImage = orderDetails?.customerPhotoFileUri;
        averageRating = orderDetails?.customerAverageRating;
        createdOn = orderDetails?.createdOn ?? DateTime.now();
        acceptedDate = orderDetails?.acceptedDate;
        status = orderDetails?.status ?? RegularOrderStatus.$Active;
        reference = orderDetails?.reference;
        price = orderDetails?.price;
        distance = orderDetails?.distanceAwayInMetres;
        dispute = orderDetails?.dispute;

        // Also fetch the original post details to get title and content
        final postProvider = vendorPostDetailsByIdFutureProvider;
        final postAsyncValue = ref.watch(postProvider(postId));
        final postDetails = postAsyncValue.valueOrNull;
        title = postDetails?.title ?? '';
        content = postDetails?.content;

        onRefresh = () {
          return Future.wait([
            ref.refresh(orderProvider(postId).future),
            ref.refresh(postProvider(postId).future),
          ]);
        };

        // Set custom status message for neighborly language
        if (status == RegularOrderStatus.$AwaitingPayment) {
          statusMessage = 'Waiting for neighbor\'s payment';
        }

        // Skip the second switch statement since we've already fetched everything
        skipSecondSwitch = true;
    }

    // Only fetch additional details if not already fetched from notification
    if (!skipSecondSwitch) {
      switch (status) {
        case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Lost:
        final orderProvider = customerPostDetailsFutureProvider;
        final orderAsyncValue = ref.watch(orderProvider(postId));
        final orderDetails = orderAsyncValue.valueOrNull;

        if (orderDetails != null) {
          onRefresh = () => ref.refresh(orderProvider(postId).future);

          orderId = orderDetails.id;
          isLoading = orderAsyncValue.isLoading;
          address = orderDetails.customerAddress ?? address;
          imageUrls = orderDetails.fileUris.isNotEmpty
              ? orderDetails.fileUris
              : imageUrls;
          username = orderDetails.customerName;
          profileImage = orderDetails.customerPhotoFileUri ?? profileImage;
          averageRating = orderDetails.customerAverageRating;
          createdOn = orderDetails.createdOn;
          acceptedDate = orderDetails.acceptedDate;
          status = orderDetails.status;
          reference = orderDetails.reference;
          price = orderDetails.price;
          distance = orderDetails.distanceAwayInMetres ?? distance;
          dispute = orderDetails.dispute;
          offer = null;
        } else {
          final provider = postAddressAndFilesFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          isLoading = asyncValue.isLoading;
          address = asyncValue.valueOrNull?.customerAddress ?? address;
          imageUrls = asyncValue.valueOrNull?.fileUris ?? imageUrls;
          offer = asyncValue.valueOrNull?.offer;
        }

      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$PendingStartConfirmation:
      case RegularOrderStatus.$Started:
      case RegularOrderStatus.$Rejected:
      case RegularOrderStatus.$Cancelled:
      case RegularOrderStatus.$Accepted:
      case RegularOrderStatus.$AwaitingPayment:
      case RegularOrderStatus.$Completed:
        final provider = customerPostDetailsFutureProvider;
        final asyncValue = ref.watch(provider(postId));
        onRefresh = () => ref.refresh(provider(postId).future);

        // Set custom status message for neighborly language
        if (status == RegularOrderStatus.$AwaitingPayment) {
          statusMessage = 'Waiting for neighbor\'s payment';
        }

        final details = asyncValue.valueOrNull;
        orderId = details?.id ?? orderId;
        isLoading = asyncValue.isLoading;
        address = details?.customerAddress ?? address;
        imageUrls = details?.fileUris ?? imageUrls;
        username = details?.customerName ?? username;
        profileImage = details?.customerPhotoFileUri ?? profileImage;
        averageRating = details?.customerAverageRating;
        createdOn = details?.createdOn ?? createdOn;
        acceptedDate = details?.acceptedDate;
        // completedDate = details?.completedDate;
        status = details?.status ?? status;
        reference = details?.reference;
        price = details?.price ?? price;
        distance = details?.distanceAwayInMetres ?? distance;
        dispute = details?.dispute;
      }
    }

    return MainDetailsPage(
      profileImage: profileImage,
      username: username,
      createdOn: createdOn,
      distance: distance,
      status: status,
      statusMessage: statusMessage,
      title: title,
      orderId: orderId,
      // Will be null if still a post yet to become an order.
      content: content,
      address: address,
      averageRating: averageRating,
      dispute: dispute,
      imageUrls: imageUrls,
      price: price,
      offer: offer,
      acceptedDate: acceptedDate,
      onRefresh: onRefresh,
      expandBottomSheet: expandBottomSheet,
      isLoading: isLoading,
      isCurrentUserCustomer: false,
      isLoadingSilently: state.isLoadingSilently,
      onPostOffer: () => notifier.onPostOffer(context),
      onReportIssue: () => notifier.onReportIssue(context, orderId!),
      onViewDisputeThread: () =>
          notifier.onViewDisputeThread(context, orderId!),
      onMarkAsComplete: () => notifier.onMarkAsComplete(context, orderId),
      imageGridIsExpanded: state.imageGridIsExpanded,
      toggleImageGridExpansion: notifier.toggleImageGridExpansion,
      onChatUser: () {
        String? phoneNumber;
        if (routedFrom == PostOrderDetailsRoutedFrom.notification ||
            routedFrom == PostOrderDetailsRoutedFrom.id) {
          final asyncValue =
              ref.read(vendorPostDetailsByIdFutureProvider(postId));
          phoneNumber = asyncValue.value?.customerPhoneNumber;
        }
        notifier.onChatUser(context, orderId!, username, profileImage, phoneNumber);
      },
      onCallUser: () {
        String? phoneNumber;
        if (routedFrom == PostOrderDetailsRoutedFrom.notification ||
            routedFrom == PostOrderDetailsRoutedFrom.id) {
          final asyncValue =
              ref.read(vendorPostDetailsByIdFutureProvider(postId));
          phoneNumber = asyncValue.value?.customerPhoneNumber;
        }
        notifier.onCallUser(context, username, phoneNumber);
      },
      onOpenMaps: () => notifier.openUserAddressOnMap(address!),
      onMoreOption: () => notifier.onMoreOption(context, offer, postId),
      onEditOffer: offer != null ? () => notifier.onEditOffer(context, offer!, postId) : null,
      reference: reference?.split('-').first,
      onTapProfile: orderId != null 
          ? () => notifier.onTapCustomerProfile(context)
          : posterUserId != null
              ? () => notifier.onTapPosterProfile(context, posterUserId!, username)
              : null,
    );
  }
}
