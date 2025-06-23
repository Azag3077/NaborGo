import 'package:flutter/material.dart';

import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';
import '../../../../screens/image_viewer/provider.dart';
import '../../providers.dart';
import '../../state.dart';
import 'main_page.dart';
import 'provider.dart';

class VendorPostOrderDetailsPage extends ConsumerWidget {
  const VendorPostOrderDetailsPage(this.pageArgs, {super.key});

  static const routeName = 'vendor-post-order-details';
  final AzagDart pageArgs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? profileImage;
    String username;
    DateTime createdOn;
    num? distance;
    FeedResponseStatus status;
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
    bool? expandBottomSheet;
    bool showInterestedHelpers = false;

    final provider = vendorPostOrderDetailsStateProvider(pageArgs.postId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    switch (pageArgs.routedFrom) {
      case OrderDetailsRoutedFrom.community:
        final item = notifier.getPostDetailsFromCommunity;
        title = item.title;
        content = item.content;
        username = item.customerName;
        profileImage = item.customerPhotoFileUri;
        distance = item.distanceAwayInMetres;
        createdOn = item.createdOn;
        imageUrls = item.fileUris;
        status = item.status;

      case OrderDetailsRoutedFrom.myOrMyPostResponse:
        final item = notifier.getPostDetailsFromMyResponse;
        username = item.posterName;
        profileImage = item.posterPhotoFileUri;
        title = item.postTitle;
        content = item.postContent;
        createdOn = item.postCreatedOn;
        price = item.price;
        status = item.status;

      case OrderDetailsRoutedFrom.myOrders:
        final item = notifier.getPostDetailsFromOrderTabView(pageArgs.orderTab);
        username = item.otherPartyName;
        profileImage = item.otherPartyPhotoFileUri;
        price = item.price;
        title = item.serviceAction;
        createdOn = item.createdOn;
        status = FeedResponseStatus.parse(item.status.label);
        item.extraDetails;

      case OrderDetailsRoutedFrom.notification:
      case OrderDetailsRoutedFrom.id:
        return const Center(child: Text('Un Implemented'));
    }

    switch (status) {
      case FeedResponseStatus.$Active:
      case FeedResponseStatus.$Available:
      case FeedResponseStatus.$Pending:
      case FeedResponseStatus.$Lost:
        if (pageArgs.isOwnedByCustomer && status.isAvailable) {
          final provider = postOffersFutureProvider;
          final asyncValue = ref.watch(provider(pageArgs.postId));
          onRefresh = () => ref.refresh(provider(pageArgs.postId).future);

          isLoading = asyncValue.isLoading;
          address = asyncValue.valueOrNull?.customerAddress ?? address;
          interestedHelpers = asyncValue.valueOrNull?.interestedHelpers;
          expandBottomSheet = state.expandBottomSheet;
          showInterestedHelpers = true;
          break;
        }

        final provider = postAddressAndFilesFutureProvider;
        final asyncValue = ref.watch(provider(pageArgs.postId));
        onRefresh = () => ref.refresh(provider(pageArgs.postId).future);

        isLoading = asyncValue.isLoading;
        address = asyncValue.valueOrNull?.customerAddress ?? address;
        imageUrls = asyncValue.valueOrNull?.fileUris ?? imageUrls;

      case FeedResponseStatus.$Accepted:
      case FeedResponseStatus.$AwaitingPayment:
      case FeedResponseStatus.$Completed:
        final provider = acceptedPostDetailsFutureProvider;
        final asyncValue = ref.watch(provider(pageArgs.postId));
        onRefresh = () => ref.refresh(provider(pageArgs.postId).future);

        final details = asyncValue.valueOrNull;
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

    return MainDetailsPage(
      profileImage: profileImage,
      username: username,
      createdOn: createdOn,
      distance: distance,
      status: status,
      title: title,
      content: content,
      address: address,
      averageRating: averageRating,
      dispute: dispute,
      imageUrls: imageUrls,
      interestedHelpers: interestedHelpers,
      showInterestedHelpers: showInterestedHelpers,
      price: price,
      acceptedDate: acceptedDate,
      onRefresh: onRefresh,
      expandBottomSheet: expandBottomSheet,
      isLoading: isLoading,
      isLoadingSilently: state.isLoadingSilently,
      toggleExpandButton: notifier.toggleExpandButton,
      onPostOffer: () => notifier.onPostOffer(context),
      onMarkAsComplete: () => notifier.onMarkAsComplete(context),
      onChatUser: () => notifier.onChatUser(context),
      onCallUser: () => notifier.onCallUser(context),
      reference: reference?.split('-').first,
    );
  }
}
