import 'package:flutter/material.dart';

import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../screens/image_viewer/provider.dart';
import '../../page.dart';
import '../../providers.dart';
import '../main_page.dart';
import 'provider.dart';

class VendorPostDetailsPage extends ConsumerWidget {
  const VendorPostDetailsPage({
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
    String? profileImage;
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
    num? price;
    DateTime? acceptedDate;
    RefreshCallback onRefresh;
    bool isLoading;
    bool? expandBottomSheet;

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
        final item = notifier.getPostDetailsFromOrderTabView(orderTab);
        username = item.otherPartyName;
        profileImage = item.otherPartyPhotoFileUri;
        price = item.price;
        title = item.serviceAction;
        createdOn = item.createdOn;
        status = item.status;

      case PostOrderDetailsRoutedFrom.notification:
      case PostOrderDetailsRoutedFrom.id:
        return const Center(child: Text('Un Implemented'));
    }

    switch (status) {
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Lost:
        final provider = postAddressAndFilesFutureProvider;
        final asyncValue = ref.watch(provider(postId));
        onRefresh = () => ref.refresh(provider(postId).future);

        isLoading = asyncValue.isLoading;
        address = asyncValue.valueOrNull?.customerAddress ?? address;
        imageUrls = asyncValue.valueOrNull?.fileUris ?? imageUrls;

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

        final details = asyncValue.valueOrNull;
        orderId = details?.id;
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
      price: price,
      acceptedDate: acceptedDate,
      onRefresh: onRefresh,
      expandBottomSheet: expandBottomSheet,
      isLoading: isLoading,
      isCustomer: false,
      isLoadingSilently: state,
      onPostOffer: () => notifier.onPostOffer(context),
      onMarkAsComplete: () => notifier.onMarkAsComplete(context),
      onChatUser: () =>
          notifier.onChatUser(context, orderId!, username, profileImage),
      onCallUser: () => notifier.onCallUser(context, username),
      reference: reference?.split('-').first,
    );
  }
}
