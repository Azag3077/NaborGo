import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../data/enums.dart';
import '../../../../../../utils/providers.dart';
import '../../../../../order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../../../../orders/vendor/provider.dart';
import '../../../../components/progress_indicator.dart';
import '../../../../layouts/layouts.dart';
import '../../../../providers.dart';
import '../../components/action_buttons_layout.dart';
import '../../components/status_layout.dart';
import '../order_list/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../data/enums.dart';
import '../../../../../orders/vendor/provider.dart';
import '../../page.dart';

class VendorRegularOrderDetailsPageFromNotification extends ConsumerWidget {
  const VendorRegularOrderDetailsPageFromNotification({
    super.key,
    required this.orderId,
    required this.data,
  });

  final String orderId;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partialDetails = VendorRegularOrderPartialDetails(
      price: data['price'],
      status: RegularOrderStatus.values.elementAt(data['status']),
      username: data['otherPartyName'],
      profileImage: data['otherPartyPhotoFileUri'],
      isOnHold: data['onHold'],
      serviceAction: data['serviceAction'],
      statusDateChanged: data['statusDateChanged'],
      createdOn: data['createdOn'],
    );

    return VendorRegularOrderDetailsPage(
      orderId: orderId,
      partialDetails: partialDetails,
    );
  }
}

// class VendorRegularOrderDetailsPageFromNotification
//     extends ConsumerStatefulWidget {
//   const VendorRegularOrderDetailsPageFromNotification({
//     super.key,
//     required this.orderId,
//     this.orderTab,
//   });
//
//   final String orderId;
//   final OrderTab? orderTab;
//
//   @override
//   ConsumerState<VendorRegularOrderDetailsPageFromNotification> createState() =>
//       _VendorRegularOrderDetailsPageFromNotificationState();
// }
//
// class _VendorRegularOrderDetailsPageFromNotificationState
//     extends ConsumerState<VendorRegularOrderDetailsPageFromNotification> {
//   @override
//   Widget build(BuildContext context) {
//     final orderId = widget.orderId;
//     final orderTab = widget.orderTab;
//     final currentUser = ref.watch(userProfileProvider)!;
//     final unreadChatCounts = ref.watch(unreadOrderChatCountProvider);
//
//     /// The provider that belongs to all order details page.
//     ///
//     /// Function:
//     /// Its state and notifier object are used by all order details page.
//     final mainProvider = orderDetailsPageStateProvider(orderId);
//     final mainNotifier = ref.watch(mainProvider.notifier);
//     final mainState = ref.watch(mainProvider);
//
//     /// The provider that belongs the order whose details
//     /// is about to be displayed here in this page.
//     ///
//     /// Function:
//     /// While we wait for the whole and latest details of the order to be
//     /// fetched and ready, the few details available from the parent
//     /// (in this case the order list) is extracted and displayed.
//     final ordersProvider = vendorOrdersFutureNotifierProvider;
//     final data = ref.read(ordersProvider(orderTab)).value!.data;
//     final prevOrderDetails = data.singleWhere((e) => e.id == orderId);
//
//     /// The provider attached to this this very.
//     ///
//     /// Function:
//     /// The provider is used to fetch the full details of the order.
//     final pageProvider = vendorRegularOrderFromOrderListProvider(orderId);
//     final pageNotifier = ref.read(pageProvider.notifier);
//     final async = ref.watch(pageProvider);
//     final orderDetails = async.valueOrNull;
//
//     /// Extract some needed values from the latest state (the page provider).
//     /// Fallback to the parent state if not available yet.
//     final price = orderDetails?.price ?? prevOrderDetails.price;
//     final status = orderDetails?.status ?? prevOrderDetails.status;
//     final username = prevOrderDetails.otherPartyName;
//     final profileImage = prevOrderDetails.otherPartyPhotoFileUri;
//     final isOnHold = orderDetails?.dispute != null || prevOrderDetails.onHold;
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Order Details')),
//       body: Column(
//         children: <Widget>[
//           SilentReloadingProgressIndicator(mainState.isSilentlyReloading),
//           Expanded(
//             child: RefreshIndicator(
//               onRefresh: () => ref.refresh(pageProvider.future),
//               child: ListView(
//                 padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 32.0.h),
//                 children: <Widget>[
//                   ServiceAndReferenceLayout(
//                     service: orderDetails?.serviceName ??
//                         prevOrderDetails.serviceAction,
//                     reference: orderDetails?.reference,
//                   ),
//
//                   if (orderDetails != null)
//                     VendorOrderStatusLayout(
//                       details: orderDetails,
//                       username: prevOrderDetails.otherPartyName,
//                       currentUserId: currentUser.id,
//                       isAccepting: mainState.isAccepting,
//                       isDeclining: mainState.isDeclining,
//                       onDeclineOrder: () =>
//                           pageNotifier.onDeclineOrder(context),
//                       onAcceptPrice: () =>
//                           pageNotifier.onAcceptOrderPrice(context),
//                       onAcceptOrder: () => pageNotifier.onAcceptOrder(context),
//                       onProposePrice: () =>
//                           pageNotifier.onSetOrderPrice(context, price),
//                       onChatUser: () => mainNotifier.enterUserChatPage(
//                           context, username, profileImage, false),
//                       onViewDisputeThread: () =>
//                           mainNotifier.enterDisputeThreadPage(context, false),
//                     ),
//                   PosterProfileAndContactLayout(
//                     userType: 'Customer',
//                     imageUrl: profileImage,
//                     username: prevOrderDetails.otherPartyName,
//                     showStatus: !async.isLoading,
//                     showContactIcons: !isOnHold,
//                     status: status,
//                     statusDateChanged: prevOrderDetails.statusDateChanged,
//                     chatCount: unreadChatCounts[orderId],
//                     // TODO: Replace with real value
//                     averageRating: 2.3,
//                     // TODO: Replace with real value
//                     distance: 23,
//                     onChatUser: () => mainNotifier.enterUserChatPage(
//                         context, username, profileImage, false),
//                     onCallUser: () =>
//                         mainNotifier.showCallUserModal(context, username),
//                   ),
//                   TaskDescriptionLayout(
//                     title: orderDetails?.requestMessage ?? 'No description',
//                   ),
//                   TaskDateAndTimeLayout(prevOrderDetails.createdOn),
//                   TaskLocationLayout(
//                     title: 'Job Location',
//                     address: orderDetails?.customerAddress,
//                     onOpenMaps: () => mainNotifier
//                         .openUserAddressOnMap(orderDetails!.customerAddress),
//                   ),
//
//                   if ((orderDetails?.fileUris ?? []).isNotEmpty)
//                     AttachedImagesLayout(
//                       imagesUrl: orderDetails!.fileUris,
//                       imageGridIsExpanded: mainState.imageGridIsExpanded,
//                       toggleImageGridExpansion:
//                           mainNotifier.toggleImageGridExpansion,
//                     ),
//                   CancelEditAndReportAProblemLayout(
//                     isCanceling: mainState.isCanceling,
//                     // Can never be true for this user.
//                     isVendorPossiblyAwol: false,
//                     isOnHold: isOnHold,
//                     status: status,
//                     onCancelOrder: () => pageNotifier.onCancelOrder(context),
//                     onReportIssue: () => pageNotifier.onReportIssue(context),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: ActionButtonsLayout(
//         details: orderDetails,
//         isCurrentUserCustomer: false,
//         isLoading: mainState.isMarking,
//         onPostOffer: () {},
//         onMarkAsComplete: () {},
//         onMarkInProgress: () => pageNotifier.onMarkAsInProgress(context),
//       ),
//     );
//   }
// }
