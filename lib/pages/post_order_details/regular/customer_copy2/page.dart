// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../components/animated_widgets.dart';
// import '../../../../components/app_buttons.dart';
// import '../../../../constants/color_constants.dart';
// import '../../../../data/enums.dart';
// import '../../../../data/models/customer_orders.dart';
// import '../../../../screens/image_viewer/provider.dart';
// import '../../components/details_layout.dart';
// import '../../components/service_and_ref_row.dart';
// import '../../page.dart';
// import '../../providers.dart';
// import '../components/banner.dart';
// import '../components/profile_and_contact_row.dart';
// import 'provider.dart';
//
// class CustomerOrderDetailsPage extends ConsumerWidget {
//   const CustomerOrderDetailsPage({
//     super.key,
//     required this.orderId,
//     required this.routedFrom,
//     this.orderTab,
//     this.object,
//   });
//
//   final String orderId;
//   final OrderTab? orderTab;
//   final PostOrderDetailsRoutedFrom routedFrom;
//   final Object? object;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final provider = customerOrderDetailsStateProvider(orderId);
//     final isSilentlyReloading = ref.watch(provider);
//     final notifier = ref.read(provider.notifier);
//
//     OrderDetails? details;
//     late final bool isLoading;
//     late final RefreshCallback onRefresh;
//
//     switch (routedFrom) {
//       case PostOrderDetailsRoutedFrom.community:
//       case PostOrderDetailsRoutedFrom.myOrMyPostResponse:
//         break;
//
//       case PostOrderDetailsRoutedFrom.myOrders:
//         details = notifier.getPostDetailsFromOrderTabView(orderTab);
//
//         final provider = customerOrderDetailsFutureProvider;
//         final asyncValue = ref.watch(provider(orderId));
//         onRefresh = () => ref.refresh(provider(orderId).future);
//
//         isLoading = asyncValue.isLoading;
//         details = details.copyWith(extraDetails: asyncValue.valueOrNull);
//
//       case PostOrderDetailsRoutedFrom.notification:
//       case PostOrderDetailsRoutedFrom.id:
//         return const Center(child: Text('Un Implemented'));
//     }
//
//     final extraDetails = details!.extraDetails!;
//     final username = details.otherPartyName.split(' ').first;
//
//     // return const Center(child: Text('Un Implemented Azag'));
//     return Column(
//       children: <Widget>[
//         CustomAnimatedSwitcher(
//           value: isSilentlyReloading,
//           child: LinearProgressIndicator(
//             color: epicBlue,
//             backgroundColor:
//             Theme.of(context).colorScheme.primaryContainer,
//             minHeight: 2.0.h,
//           ),
//         ),
//         Expanded(
//           child: RefreshIndicator(
//             onRefresh: onRefresh,
//             child: ListView(
//               padding: EdgeInsets.fromLTRB(16.0.w, 8.0.h, 16.0.w, 64.0.h),
//               children: <Widget>[
//                 ServiceAndRefRow(
//                   service: 'Service',
//                   reference: extraDetails.reference.split('-').first,
//                 ),
//
//                 if (!isSilentlyReloading)
//                   StatusBanner(
//                     orderDetails: details,
//                     username: username,
//                     isAccepting: isAccepting,
//                     isCanceling: isCanceling,
//                     isConfirmingProgress: isConfirmingProgress,
//                     isReportingNotStarted: isReportingNotStarted,
//                     onAcceptPrice: () => notifier.onAcceptPrice(context),
//                     onCancelOrder: () => notifier.onCancelOrder(context),
//                     onProposePrice: () =>
//                         notifier.onProposePrice(context),
//                     onChatUser: () => notifier.onChatUser(context),
//                     onViewDisputeThread: () =>
//                         notifier.onViewDisputeThread(context),
//                     onConfirmInProgress: () =>
//                         notifier.onConfirmInProgress(context),
//                     onServiceHasStarted: () =>
//                         notifier.onServiceHasStarted(context),
//                   ),
//
//                 /// 📋 Profile & Contact Row
//                 ProfileAndContactRow(
//                   userType: 'Vendor',
//                   imageUrl: details.otherPartyPhotoFileUri,
//                   username: username,
//                   averageRating: extraDetails.vendorAverageRating,
//                   showStatus: !isLoading,
//                   status: details.status,
//                   statusDateChanged: details.statusDateChanged,
//                   showContactIcons: extraDetails.dispute == null,
//                   onChatUser: () => notifier.onChatUser(context),
//                   onCallUser: () => notifier.onCallUser(context),
//                 ),
//                 8.0.verticalSpace,
//                 Divider(height: 18.0.h),
//
//                 /// 📋 Request Details
//                 PostDetailLayout(
//                   username: 'customerName',
//                   title: extraDetails.requestMessage ?? 'No description',
//                   address: extraDetails.customerAddress,
//                   createdOn: details.createdOn,
//                   fileUris: extraDetails.fileUris,
//                   isLoading: false,
//                   isCustomer: true,
//                   status: RegularOrderStatus.$Completed,
//                 ),
//
//                 if (extraDetails.status.isCreated ||
//                     extraDetails.status.isAccepted) ...[
//                   4.0.verticalSpace,
//                   Row(
//                     spacing: 12.0.w,
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: <Widget>[
//                       Expanded(
//                         child: AppButton.outlinedError(
//                           onPressed: () =>
//                               notifier.onCancelOrder(context, orderId),
//                           isLoading: isCanceling,
//                           text: 'Cancel',
//                         ),
//                       ),
//                       Expanded(
//                         child: AppButton.filled(
//                           onPressed: isCanceling
//                               ? null
//                               : () =>
//                               notifier.onEditOrderDetails(context),
//                           text: 'Edit',
//                         ),
//                       ),
//                     ],
//                   ),
//                   Divider(height: 24.0.h),
//                 ] else if (extraDetails.status.isStarted &&
//                     extraDetails.isVendorPossiblyAwol &&
//                     extraDetails.dispute == null) ...[
//                   32.0.verticalSpace,
//                   Center(
//                     child: Text(
//                       'Having issue with this order?',
//                       style: Theme.of(context).textTheme.titleSmall,
//                     ),
//                   ),
//                   8.0.verticalSpace,
//                   Center(
//                     child: AppButton.outlinedPrimary(
//                       text: 'Report a Problem',
//                       onPressed: () => notifier.onReportIssue(context),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//
//     // return MainDetailsPage(
//     //   profileImage: profileImage,
//     //   username: username,
//     //   createdOn: createdOn,
//     //   distance: distance,
//     //   status: status,
//     //   title: title,
//     //   content: content,
//     //   address: address,
//     //   averageRating: averageRating,
//     //   dispute: dispute,
//     //   imageUrls: imageUrls,
//     //   price: price,
//     //   acceptedDate: acceptedDate,
//     //   onRefresh: onRefresh,
//     //   expandBottomSheet: expandBottomSheet,
//     //   isLoading: isLoading,
//     //   isCustomer: false,
//     //   isLoadingSilently: state,
//     //   onPostOffer: () => notifier.onPostOffer(context),
//     //   onMarkAsComplete: () => notifier.onMarkAsComplete(context),
//     //   onChatUser: () =>
//     //       notifier.onChatUser(context, orderId!, username, profileImage),
//     //   onCallUser: () => notifier.onCallUser(context, username),
//     //   reference: reference?.split('-').first,
//     // );
//   }
// }
