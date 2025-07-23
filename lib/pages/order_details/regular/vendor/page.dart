import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/enums.dart';
import '../../../../pages/orders/vendor/provider.dart';
import '../../../post/main_page.dart';
import '../../../post_and_regular_order_details/vendor/regular_order/from/order_list/page.dart';
import '../../page.dart';
import 'provider.dart';

class VendorOrderDetailsPage extends ConsumerWidget {
  const VendorOrderDetailsPage({
    super.key,
    required this.orderId,
    required this.routedFrom,
    this.orderTab,
    this.object,
  });

  final String orderId;
  final OrderTab? orderTab;
  final PostOrderDetailsRoutedFrom routedFrom;
  final Object? object;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // String username;
    // DateTime createdOn;
    // num? distance;
    // RegularOrderStatus status;
    // String title;
    // String? content;
    // String? address;
    // double? averageRating;
    // Dispute? dispute;
    // List<String>? imageUrls;
    // Offer? offer;
    // num? price;
    // DateTime? acceptedDate;
    // RefreshCallback onRefresh;
    // bool isLoading;
    // bool? expandBottomSheet;

    // // final provider = vendorPostOrderDetailsStateProvider(orderId);
    // final provider = vendorRegularOrderDetailsPageProvider(orderId);
    // final state = ref.watch(provider);
    // final notifier = ref.read(provider.notifier);

    // switch (routedFrom) {
    //   case PostOrderDetailsRoutedFrom.community:
    //     final item = notifier.getPostDetailsFromCommunity;
    //     title = item.title;
    //     content = item.content;
    //     username = item.customerName;
    //     profileImage = item.customerPhotoFileUri;
    //     distance = item.distanceAwayInMetres;
    //     createdOn = item.createdOn;
    //     imageUrls = item.fileUris;
    //     status = item.status;
    //
    //   case PostOrderDetailsRoutedFrom.myOrMyPostResponse:
    //     final item = notifier.getPostDetailsFromMyResponse;
    //     username = item.posterName;
    //     profileImage = item.posterPhotoFileUri;
    //     title = item.postTitle;
    //     content = item.postContent;
    //     createdOn = item.postCreatedOn;
    //     price = item.price;
    //     status = item.status;
    //
    //   case PostOrderDetailsRoutedFrom.myOrders:
    //     final item = notifier.getVendorPostOrderFromOrderTabView(orderTab);
    //     username = item.otherPartyName;
    //     profileImage = item.otherPartyPhotoFileUri;
    //     price = item.price;
    //     title = item.serviceAction;
    //     createdOn = item.createdOn;
    //     status = item.status;
    //
    //   case PostOrderDetailsRoutedFrom.notification:
    //   case PostOrderDetailsRoutedFrom.id:
    //     final provider = vendorPostDetailsByIdFutureProvider;
    //     // final asyncValue = ref.watch(provider(orderId));
    //     // onRefresh = () => ref.refresh(provider(orderId).future);
    //     //
    //     // if (asyncValue.isLoading) {
    //     //   return Scaffold(
    //     //     appBar: AppBar(title: const Text('Task Details')),
    //     //     body: Center(
    //     //       child: CircularProgressIndicator(
    //     //         color: epicBlue,
    //     //         strokeCap: StrokeCap.round,
    //     //         backgroundColor: Theme.of(context).colorScheme.primaryContainer,
    //     //       ),
    //     //     ),
    //     //   );
    //     // }
    //     //
    //     // if (asyncValue.hasError) {
    //     //   return Scaffold(
    //     //     appBar: AppBar(title: const Text('Task Details')),
    //     //     body: Padding(
    //     //       padding: EdgeInsets.only(top: 100.0.h),
    //     //       child: NetworkErrorWidget(
    //     //         error: asyncValue.error!,
    //     //         stackTrace: asyncValue.stackTrace!,
    //     //         actionCallback: onRefresh,
    //     //       ),
    //     //     ),
    //     //   );
    //     // }
    //     //
    //     // final details = asyncValue.value!;
    //     // isLoading = asyncValue.isLoading;
    //     // // id = details.id;
    //     // // userId = details.userId;
    //     // // postId = details.postId;
    //     // title = details.title;
    //     // content = details.content;
    //     // username = details.customerName;
    //     // profileImage = details.customerPhotoFileUri;
    //     // // distanceAwayInMetres = details.distanceAwayInMetres;
    //     // createdOn = details.createdOn;
    //     // imageUrls = details.fileUris;
    //     // // hasSubmittedOffer = details.hasSubmittedOffer;
    //     // status = details.status;
    // }
    ///
    // switch (status) {
    //   case RegularOrderStatus.$Active:
    //   case RegularOrderStatus.$Available:
    //   case RegularOrderStatus.$Pending:
    //   case RegularOrderStatus.$Lost:
    //     final provider = postAddressAndFilesFutureProvider;
    //     final asyncValue = ref.watch(provider(orderId));
    //     onRefresh = () => ref.refresh(provider(orderId).future);
    //
    //     isLoading = asyncValue.isLoading;
    //     address = asyncValue.valueOrNull?.customerAddress ?? address;
    //     imageUrls = asyncValue.valueOrNull?.fileUris ?? imageUrls;
    //     offer = asyncValue.valueOrNull?.offer;
    //
    //   case RegularOrderStatus.$Created:
    //   case RegularOrderStatus.$PendingStartConfirmation:
    //   case RegularOrderStatus.$Started:
    //   case RegularOrderStatus.$Rejected:
    //   case RegularOrderStatus.$Cancelled:
    //   case RegularOrderStatus.$Accepted:
    //   case RegularOrderStatus.$AwaitingPayment:
    //   case RegularOrderStatus.$Completed:
    //     final provider = customerPostDetailsFutureProvider;
    //     final asyncValue = ref.watch(provider(orderId));
    //     onRefresh = () => ref.refresh(provider(orderId).future);
    //
    //     final details = asyncValue.valueOrNull;
    //     orderId = details?.id ?? orderId;
    //     isLoading = asyncValue.isLoading;
    //     address = details?.customerAddress ?? address;
    //     imageUrls = details?.fileUris ?? imageUrls;
    //     username = details?.customerName ?? username;
    //     profileImage = details?.customerPhotoFileUri ?? profileImage;
    //     averageRating = details?.customerAverageRating;
    //     createdOn = details?.createdOn ?? createdOn;
    //     acceptedDate = details?.acceptedDate;
    //     // completedDate = details?.completedDate;
    //     status = details?.status ?? status;
    //     reference = details?.reference;
    //     price = details?.price ?? price;
    //     distance = details?.distanceAwayInMetres ?? distance;
    //     dispute = details?.dispute;
    // }

    // return Scaffold();

    // return MainDetailsPage(
    //   profileImage: profileImage,
    //   username: username,
    //   createdOn: createdOn,
    //   distance: distance,
    //   status: status,
    //   title: title,
    //   orderId: orderId, // Will be null if still a post yet to become an order.
    //   content: content,
    //   address: address,
    //   averageRating: averageRating,
    //   dispute: dispute,
    //   imageUrls: imageUrls,
    //   price: price,
    //   offer: offer,
    //   acceptedDate: acceptedDate,
    //   onRefresh: onRefresh,
    //   expandBottomSheet: expandBottomSheet,
    //   isLoading: isLoading,
    //   isCurrentUserCustomer: false,
    //   isLoadingSilently: state.isLoadingSilently,
    //   onPostOffer: () => notifier.onPostOffer(context),
    //   onReportIssue: () => notifier.onReportIssue(context, orderId!),
    //   onViewDisputeThread: () => notifier.onViewDisputeThread(context, orderId!),
    //   onMarkAsComplete: () => notifier.onMarkAsComplete(context, orderTab, orderId),
    //   imageGridIsExpanded: state.imageGridIsExpanded,
    //   toggleImageGridExpansion: notifier.toggleImageGridExpansion,
    //   onChatUser: () =>
    //       notifier.onChatUser(context, orderId!, username, profileImage),
    //   onCallUser: () => notifier.onCallUser(context, username),
    //   // onEdit: () => notifier.onEdit(context, username),
    //   reference: reference?.split('-').first,
    // );

    final provider = vendorOrdersFutureNotifierProvider(orderTab);
    final data = ref.read(provider).value!.data;
    final order = data.singleWhere((e) => e.id == orderId);
    order.id;
    final stateAsyncValue = ref.watch(provider).valueOrNull!.data;
    final notifier = ref.read(provider.notifier);
    final async = ref.watch(vendorRegularOrderDetailsPageProvider(orderId));
    final extraDetails = async.valueOrNull;

    return VendorRegularOrderDetailsPageFromOrderList(
      orderId: orderId,
      orderTab: orderTab,
    );
    return MainDetailsPage(
      extraDetails: extraDetails,
      profileImage: order.otherPartyPhotoFileUri,
      username: order.otherPartyName,
      createdOn: order.createdOn,
      // distance: extraDetails?.distance,
      status: order.status,
      title: order.serviceAction,
      orderId: orderId,
      // Will be null if still a post yet to become an order.
      content: extraDetails?.requestMessage,
      address: extraDetails?.customerAddress,

      // averageRating: averageRating,
      dispute: extraDetails?.dispute,
      imageUrls: extraDetails?.fileUris,
      price: extraDetails?.price,
      // offer: offer,
      acceptedDate: extraDetails?.acceptedDate,
      onRefresh: () =>
          ref.refresh(vendorRegularOrderDetailsPageProvider(orderId).future),
      // expandBottomSheet: expandBottomSheet,
      // expandBottomSheet: false,
      isLoading: async.isLoading,
      isCurrentUserCustomer: false,
      isLoadingSilently: false,
      // isLoadingSilently: state.isLoadingSilently,
      // onPostOffer: () => notifier.onPostOffer(context),
      onPostOffer: () {},
      // onReportIssue: () => notifier.onReportIssue(context, orderId!),
      onReportIssue: () {},
      // onViewDisputeThread: () =>
      //     notifier.onViewDisputeThread(context, orderId!),
      onViewDisputeThread: () {},
      // onMarkAsComplete: () =>
      //     notifier.onMarkAsComplete(context, orderTab, orderId),
      onMarkAsComplete: () {},
      // imageGridIsExpanded: state.imageGridIsExpanded,
      // toggleImageGridExpansion: notifier.toggleImageGridExpansion,
      onChatUser: null,
      onCallUser: null,
      toggleImageGridExpansion: () {},
      // onChatUser: () =>
      //     notifier.onChatUser(context, orderId!, username, profileImage),
      // onCallUser: () => notifier.onCallUser(context, username),
      // onEdit: () => notifier.onEdit(context, username),
      reference: extraDetails?.reference.split('-').first,
      // hasReviewed: extraDetails!.h,
    );
  }
}
