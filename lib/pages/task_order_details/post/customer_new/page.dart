import 'package:flutter/material.dart';

import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/offer.dart';
import '../../../../screens/image_viewer/provider.dart';
import '../../../../utils/providers.dart';
import '../../providers.dart';
import '../../state.dart';
import 'c_provider.dart';
import 'main_page.dart';
import 'v_provider.dart';

class PostOrderDetailsPageBuilder extends StatelessWidget {
  const PostOrderDetailsPageBuilder(this.pageArgs, {super.key});

  static const routeName = 'post-order-details';
  final PostOrderDetailsPageBuilderArgs pageArgs;

  @override
  Widget build(BuildContext context) {
    if (pageArgs.isOwnedByCustomer) {
      return CustomerPostOrderDetailsPage(
        postId: pageArgs.postId,
        isRegularOrder: pageArgs.isRegularOrder,
        routedFrom: pageArgs.routedFrom,
        orderTab: pageArgs.orderTab,
        object: pageArgs.object,
      );
    }

    return VendorPostOrderDetailsPage(
      postId: pageArgs.postId,
      isRegularOrder: pageArgs.isRegularOrder,
      routedFrom: pageArgs.routedFrom,
      orderTab: pageArgs.orderTab,
      object: pageArgs.object,
    );
  }
}

class CustomerPostOrderDetailsPage extends ConsumerWidget {
  const CustomerPostOrderDetailsPage({
    super.key,
    required this.postId,
    required this.isRegularOrder,
    required this.routedFrom,
    this.orderTab,
    this.object,
  });

  final dynamic postId;
  final bool isRegularOrder;
  final OrderTab? orderTab;
  final OrderDetailsRoutedFrom routedFrom;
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
    bool? expandBottomSheet;
    bool showInterestedHelpers = false;
    bool? hasReviewed;

    final provider = customerPostOrderDetailsStateProvider(postId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    switch (routedFrom) {
      case OrderDetailsRoutedFrom.community:
        final item = notifier.getPostDetailsFromCommunity;
        title = item.title;
        content = item.content;
        username = item.customerName;
        profileImage = item.customerPhotoFileUri;
        createdOn = item.createdOn;
        imageUrls = item.fileUris;
        status = item.status;

      case OrderDetailsRoutedFrom.myOrMyPostResponse:
        final userprofile = ref.watch(userProfileProvider)!;
        final item = notifier.getPostDetailsFromMyPost;
        username = userprofile.fullName;
        title = item.title;
        content = item.content;
        status = item.status;
        createdOn = item.createdOn;
        imageUrls = item.fileUris;

      case OrderDetailsRoutedFrom.myOrders:
        final item = notifier.getPostDetailsFromOrderTabView(orderTab);
        username = item.otherPartyName;
        profileImage = item.otherPartyPhotoFileUri;
        price = item.price;
        title = item.serviceAction;
        createdOn = item.createdOn;
        status = RegularOrderStatus.parse(item.status.label);
        item.extraDetails;

      case OrderDetailsRoutedFrom.notification:
      case OrderDetailsRoutedFrom.id:
        return const Center(child: Text('Un Implemented'));
    }

    switch (status) {
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Lost:
        if (status.isPending) {
          final provider = postOffersFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          isLoading = asyncValue.isLoading;
          address = asyncValue.valueOrNull?.address ?? address;
          interestedHelpers = asyncValue.valueOrNull?.interestedHelpers;
          expandBottomSheet = state.expandBottomSheet;
          showInterestedHelpers = true;
        } else {
          final provider = postAddressAndFilesFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          isLoading = asyncValue.isLoading;
          address = asyncValue.valueOrNull?.customerAddress ?? address;
          imageUrls = asyncValue.valueOrNull?.fileUris ?? imageUrls;
        }

      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Accepted:
      case RegularOrderStatus.$AwaitingPayment:
      case RegularOrderStatus.$Completed:
      case RegularOrderStatus.$Created:
        if (isRegularOrder) {
          final provider = customerRegularOrderDetailsFutureProvider;
          final asyncValue = ref.watch(provider(postId));
          onRefresh = () => ref.refresh(provider(postId).future);

          final details = asyncValue.valueOrNull;
          isLoading = asyncValue.isLoading;
          details?.status;

          title = details?.serviceName ?? title;
          content = details?.requestMessage;
          averageRating = details?.vendorAverageRating;
          // vendorReviewCount = details?.vendorReviewCount ?? vendorReviewCount;
          address = details?.customerAddress ?? address;
          reference = details?.reference ?? reference;
          acceptedDate = details?.acceptedDate ?? acceptedDate;
          // completedDate = details?.completedDate ?? completedDate;
          imageUrls = details?.fileUris;
          price = details?.price ?? price;
          // priceAgreed = details?.priceAgreed ?? priceAgreed;
          dispute = details?.dispute ?? dispute;
          // isVendorPossiblyAwol = details?.isVendorPossiblyAwol ?? isVendorPossiblyAwol;
          hasReviewed = details?.hasReviewed ?? hasReviewed;
          // priceLastProposedByCurrentUser = details?.priceLastProposedByCurrentUser ?? priceLastProposedByCurrentUser;
          // cancelledByCurrentUser = details?.cancelledByCurrentUser ?? cancelledByCurrentUser;
          // startAgreed = details?.startAgreed ?? startAgreed;
          // startAgreementReinitiated = details?.startAgreementReinitiated ?? startAgreementReinitiated;
          status = RegularOrderStatus.parse(details?.status.label ?? status.label);
          break;
        }
        final provider = vendorPostDetailsFutureProvider;
        final asyncValue = ref.watch(provider(postId));
        onRefresh = () => ref.refresh(provider(postId).future);

        final details = asyncValue.valueOrNull;
        isLoading = asyncValue.isLoading;

        orderId = details?.id;
        username = details?.vendorName ?? username;
        profileImage = details?.vendorPhotoFileUri ?? profileImage;
        averageRating = details?.vendorAverageRating ?? averageRating;
        address = details?.customerAddress ?? address;
        createdOn = details?.createdOn ?? createdOn;
        acceptedDate = details?.acceptedDate;
        // completedDate = details?.completedDate;
        status =
            RegularOrderStatus.parse(details?.status.label ?? status.label);
        price = details?.price;
        hasReviewed = details?.hasReviewed;
        // statusDateChanged = details?.statusDateChanged;
        reference = details?.reference;
        dispute = details?.dispute;

      default:
        print('UNIMPLEMENTED 5 $status');
        throw Exception();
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
      isCustomer: true,
      isLoadingSilently: state.isLoadingSilently,
      onChatUser: () =>
          notifier.onChatUser(context, orderId!, username, profileImage),
      onCallUser: () => notifier.onCallUser(context, username),
      onMakePayment: () => notifier.onMakePayment(context),
      onReviewOrder: () => notifier.onReviewOrder(context, orderId!),
      reference: reference?.split('-').first,
    );
  }
}

class VendorPostOrderDetailsPage extends ConsumerWidget {
  const VendorPostOrderDetailsPage({
    super.key,
    required this.postId,
    required this.isRegularOrder,
    required this.routedFrom,
    this.orderTab,
    this.object,
  });

  final int postId;
  final bool isRegularOrder;
  final OrderTab? orderTab;
  final OrderDetailsRoutedFrom routedFrom;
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
        final item = notifier.getPostDetailsFromOrderTabView(orderTab);
        username = item.otherPartyName;
        profileImage = item.otherPartyPhotoFileUri;
        price = item.price;
        title = item.serviceAction;
        createdOn = item.createdOn;
        status = RegularOrderStatus.parse(item.status.label);
        item.extraDetails;

      case OrderDetailsRoutedFrom.notification:
      case OrderDetailsRoutedFrom.id:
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

      default:
        print('UNIMPLEMENTED 6');
        throw Exception();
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
