// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../data/models/orders.dart';
// import '../../components/progress_indicator.dart';
// import '../../layouts/layouts.dart';
// import '../../providers.dart';
// import 'components/action_buttons_layout.dart';
// import 'components/status_layout.dart';
// import 'provider.dart';
//
// class MainCustomerPostOrderPage extends StatelessWidget {
//   const MainCustomerPostOrderPage({
//     super.key,
//     required this.order,
//     required this.details,
//     required this.currentUserId,
//     required this.isLoading,
//     required this.unreadChatCount,
//     required this.mainState,
//     required this.mainNotifier,
//     required this.pageNotifier,
//     required this.onRefresh,
//   });
//
//   final CustomerOrderDetails? details;
//   final String currentUserId;
//   final bool isLoading;
//   final int? unreadChatCount;
//   final OrderDetailsPageState mainState;
//   final RegularOrder order;
//   final OrderDetailsPageNotifier mainNotifier;
//   final CustomerPostOrderNotifier pageNotifier;
//   final RefreshCallback onRefresh;
//
//   @override
//   Widget build(BuildContext context) {
//     final price = details?.price ?? order.price;
//     final status = details?.status ?? order.status;
//     final username = order.otherPartyName;
//     final profileImage = order.otherPartyPhotoFileUri;
//     final isOnHold = details?.dispute != null || order.onHold;
//     final service = details?.serviceName ?? order.serviceAction;
//     final statusDateChanged = order.statusDateChanged;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Order Details'),
//         actions: <Widget>[
//           if (status.isPending || status.isAvailable)
//             IconButton(
//               // onPressed: onMoreOption,
//               onPressed: () {},
//               icon: const Icon(Icons.more_vert),
//             ),
//         ],
//       ),
//       body: Column(
//         children: <Widget>[
//           SilentlyReloadingProgressIndicator(mainState.isSilentlyReloading),
//           Expanded(
//             child: RefreshIndicator(
//               onRefresh: onRefresh,
//               child: ListView(
//                 padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 32.0.h),
//                 children: <Widget>[
//                   ServiceAndReferenceLayout(
//                     service: service,
//                     reference: details?.reference,
//                   ),
//                   if (!mainState.isSilentlyReloading)
//                     CustomerOrderStatusLayout(
//                       details: details,
//                       username: username.split(' ').first,
//                       currentUserId: currentUserId,
//                       isAccepting: mainState.isAccepting,
//                       isCanceling: mainState.isCanceling,
//                       isConfirmingProgress: mainState.isConfirmingProgress,
//                       isReportingNotStarted: mainState.isReportingNotStarted,
//                       onAcceptPrice: () =>
//                           pageNotifier.onAcceptOrderPrice(context),
//                       onCancelOrder: () =>
//                           pageNotifier.onCancelOrder(context),
//                       onProposePrice: () =>
//                           pageNotifier.onSetOrderPrice(context, price),
//                       onChatUser: () => mainNotifier.enterUserChatPage(
//                           context, username, profileImage, false),
//                       onViewDisputeThread: () =>
//                           mainNotifier.enterDisputeThreadPage(context, false),
//                       onConfirmInProgress: () =>
//                           pageNotifier.onConfirmInProgress(context),
//                       onServiceHasStarted: () =>
//                           pageNotifier.onServiceHasStarted(context),
//                     ),
//                   PosterProfileAndContactLayout(
//                     userType: 'Vendor',
//                     imageUrl: profileImage,
//                     username: username,
//                     showStatus: !isLoading,
//                     showContactIcons: !isOnHold,
//                     status: status,
//                     statusDateChanged: statusDateChanged,
//                     chatCount: unreadChatCount,
//                     // TODO: Replace with real value
//                     averageRating: 2.3,
//                     onChatUser: () => mainNotifier.enterUserChatPage(
//                         context, username, profileImage, false),
//                     onCallUser: () =>
//                         mainNotifier.showCallUserModal(context, username),
//                   ),
//                   TaskDescriptionLayout(
//                     title: details?.requestMessage ?? 'No description',
//                     content: "Azag",
//                     onEdit: status.isPending || status.isCreated
//                         ? () => pageNotifier.onEditOrder(context)
//                         : null,
//                   ),
//                   TaskDateAndTimeLayout(order.createdOn),
//                   TaskLocationLayout(
//                     title: 'My Location',
//                     address: details?.customerAddress,
//                     onOpenMaps: () => mainNotifier
//                         .openUserAddressOnMap(details!.customerAddress),
//                   ),
//                   if (details?.priceAgreed == true) PriceLayout(price),
//                   if ((details?.fileUris ?? []).isNotEmpty)
//                     AttachedImagesLayout(
//                       imagesUrl: details!.fileUris,
//                       imageGridIsExpanded: mainState.imageGridIsExpanded,
//                       toggleImageGridExpansion:
//                           mainNotifier.toggleImageGridExpansion,
//                     ),
//                   CancelEditAndReportAProblemLayout(
//                     isCanceling: mainState.isCanceling,
//                     isVendorPossiblyAwol:
//                         details?.isVendorPossiblyAwol ?? false,
//                     isOnHold: isOnHold,
//                     status: status,
//                     onEdit: status.isPending || status.isCreated
//                         ? () => pageNotifier.onEditOrder(context)
//                         : null,
//                     onCancelOrder: () => pageNotifier.onCancelOrder(context),
//                     onReportIssue: () => pageNotifier.onReportIssue(context),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: CustomerPostActionButtonsLayout(
//         price: price,
//         status: status,
//         onMakePayment: () => pageNotifier.onMakePayment(context),
//         onReviewOrder: () => pageNotifier.onReviewOrder(context),
//       ),
//     );
//   }
// }
