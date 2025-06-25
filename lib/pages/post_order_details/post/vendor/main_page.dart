// import 'package:flutter/cupertino.dart' hide RefreshCallback;
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../components/animated_widgets.dart';
// import '../../../../constants/color_constants.dart';
// import '../../../../core/extensions/num.dart';
// import '../../../../data/enums.dart';
// import '../../../../data/models/customer_orders.dart';
// import '../../../../data/models/feed.dart';
// import '../../../../data/models/offer.dart';
// import '../../../../screens/image_viewer/provider.dart';
// import '../../components/details_layout.dart';
// import '../../components/interested_helpers_view.dart';
// import '../../components/service_and_ref_row.dart';
// import '../../regular/components/profile_and_contact_row.dart';
// import '../components/base_button.dart';
//
// class MainDetailsPage extends ConsumerWidget {
//   const MainDetailsPage({
//     super.key,
//     required this.profileImage,
//     required this.username,
//     required this.createdOn,
//     required this.distance,
//     required this.status,
//     required this.title,
//     required this.content,
//     this.address,
//     this.reference,
//     this.averageRating,
//     this.dispute,
//     required this.imageUrls,
//
//     /// For customers with pending status
//     required this.interestedHelpers,
//     required this.selectedOfferId,
//     required this.isAcceptingOffer,
//     required this.onAcceptOffer,
//     required this.onIgnoreOffer,
//     required this.onOfferProfile,
//     this.showInterestedHelpers = false,
//     required this.price,
//     this.acceptedDate,
//     this.expandBottomSheet,
//     required this.isLoading,
//     required this.isCustomer,
//     required this.isLoadingSilently,
//     required this.toggleExpandButton,
//     required this.onRefresh,
//     required this.onPostOffer,
//     required this.onChatUser,
//     required this.onCallUser,
//     required this.onMarkAsComplete,
//   });
//
//   final String? profileImage;
//   final String username;
//   final DateTime createdOn;
//   final num? distance; // Not in response
//   final RegularOrderStatus status;
//   final String title;
//   final String? content; // Not in order
//   final String? address; // Not in community, response and order
//   final String? reference; // Not in community, response and order
//   final double? averageRating; // Not in community, response and order
//   final Dispute? dispute; // Not in community, response and order
//   final List<String>? imageUrls; // Not in response and order
//
//   /// For customers with pending status
//   final List<InterestedHelper>? interestedHelpers;
//   final bool showInterestedHelpers;
//   final int? selectedOfferId;
//   final bool? isAcceptingOffer;
//   final ValueChanged<int> onAcceptOffer;
//   final ValueChanged<int> onIgnoreOffer;
//   final ValueChanged<InterestedHelper> onOfferProfile;
//
//   final num? price; // Not in community, response and order
//   final DateTime? acceptedDate; // Not in community and response and order
//   final bool? expandBottomSheet;
//   final bool isLoading;
//   final bool isCustomer;
//   final bool isLoadingSilently;
//   final VoidCallback? toggleExpandButton;
//   final VoidCallback? onPostOffer;
//   final VoidCallback? onMarkAsComplete;
//   final VoidCallback? onChatUser;
//   final VoidCallback? onCallUser;
//   final RefreshCallback onRefresh;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     print(isCustomer);
//     return Scaffold(
//       appBar: AppBar(title: const Text('Task Details')),
//       body: Column(
//         children: <Widget>[
//           CustomAnimatedSwitcher(
//             value: isLoadingSilently,
//             child: LinearProgressIndicator(
//               color: epicBlue,
//               backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//               minHeight: 2.0.h,
//             ),
//           ),
//           Expanded(
//             child: RefreshIndicator(
//               onRefresh: onRefresh,
//               child: ListView(
//                 padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 32.0.h),
//                 children: <Widget>[
//                   /// Poster Profile, Post Description, DateTime and Address
//                   if (!status.isAvailable &&
//                       !status.isPending &&
//                       !status.isLost)
//                     ServiceAndRefRow(
//                       service: 'Post request',
//                       reference: reference,
//                     ),
//
//                   /// 📋 Profile & Contact Row
//                   ProfileAndContactRow(
//                     userType: true ? 'Poster Details' : 'Helping Neighbor',
//                     imageUrl: profileImage,
//                     username: username,
//                     averageRating: averageRating,
//                     showStatus: !isLoading,
//                     distance: distance,
//                     status: status,
//                     statusDateChanged: createdOn,
//                     showContactIcons: !status.isPending &&
//                         !status.isAvailable &&
//                         !status.isLost &&
//                         dispute == null,
//                     onChatUser: onChatUser,
//                     onCallUser: onCallUser,
//                   ),
//                   8.0.verticalSpace,
//                   Divider(height: 18.0.h),
//
//                   /// 📋 Request Details
//                   PostDetailLayout(
//                     username: username,
//                     title: title,
//                     content: content,
//                     address: address,
//                     createdOn: createdOn,
//                     fileUris: imageUrls ?? [],
//                     isLoading: isLoading,
//                     isCustomer: isCustomer,
//                     status: status,
//                   ),
//
//                   ///
//                   if (!status.isPending && !status.isAvailable) ...[
//                     8.0.verticalSpace,
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: <Widget>[
//                         Text(
//                           'Total cost',
//                           style: TextStyle(
//                             fontWeight: FontWeight.w500,
//                             fontSize: 16.0.sp,
//                             color: const Color(0xFF222222),
//                           ),
//                         ),
//                         CustomAnimatedSwitcher(
//                           value: price != null,
//                           axis: Axis.horizontal,
//                           placeholder: Padding(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: 8.0.w,
//                               vertical: 2.0.h,
//                             ),
//                             child: SizedBox.square(
//                               dimension: 14.0.w,
//                               child: CircularProgressIndicator(
//                                 color: epicBlue,
//                                 strokeWidth: 2.0.w,
//                                 strokeCap: StrokeCap.round,
//                                 backgroundColor: epicBlueSecondary,
//                               ),
//                             ),
//                           ),
//                           child: Text(
//                             price?.toPrice() ?? '',
//                             style: TextStyle(
//                               fontWeight: FontWeight.w500,
//                               fontSize: 16.0.sp,
//                               color: const Color(0xFF222222),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     8.0.verticalSpace,
//                     const Divider(),
//                     32.0.verticalSpace,
//                     if (status.isActive)
//                       Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 12.0.w,
//                           vertical: 8.0.h,
//                         ),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(12.0.r),
//                           color: tileColor,
//                         ),
//                         child: Row(
//                           spacing: 4.0.w,
//                           mainAxisSize: MainAxisSize.min,
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: <Widget>[
//                             Icon(
//                               CupertinoIcons.check_mark_circled_solid,
//                               color: epicBlue,
//                               size: 18.0,
//                             ),
//                             Flexible(
//                               child: Text(
//                                 '$username is currently helping you',
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.grey.shade700,
//                                   fontSize: 13.0.sp,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                   if (showInterestedHelpers)
//                     InterestedHelpersView(
//                       isLoading: isLoading,
//                       onRefresh: onRefresh,
//                       interestedUsers: interestedHelpers,
//                       selectedOfferId: selectedOfferId,
//                       isAcceptingOffer: isAcceptingOffer,
//                       onAcceptOffer: onAcceptOffer,
//                       onIgnoreOffer: onIgnoreOffer,
//                       onOfferProfile: onOfferProfile,
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: expandBottomSheet == null
//           ? ActionButton(
//               isCustomer: isCustomer,
//               status: status,
//               price: price,
//               onPostOffer: onPostOffer,
//               onMarkAsComplete: onMarkAsComplete,
//               // onMakePayment: () => notifier.onMakePayment(context),
//               // onReviewOrder: () => notifier.onReviewOrder(
//               //     context, orderDetails.extraDetails!.id),
//             )
//           : null,
//       // bottomSheet: expandBottomSheet == null
//       //     ? null
//       //     : SafeArea(
//       //         child: Container(
//       //           width: double.infinity,
//       //           padding: EdgeInsets.symmetric(vertical: 16.0.h),
//       //           decoration: BoxDecoration(
//       //             color: Colors.white,
//       //             borderRadius: BorderRadius.vertical(
//       //               top: Radius.circular(30.0.r),
//       //             ),
//       //             boxShadow: <BoxShadow>[
//       //               BoxShadow(
//       //                 color: Colors.black.withValues(alpha: .1),
//       //                 offset: Offset(0, -1.0.h),
//       //                 spreadRadius: 1.0.r,
//       //                 blurRadius: 3.0.r,
//       //               ),
//       //             ],
//       //           ),
//       //           child: Column(
//       //             mainAxisSize: MainAxisSize.min,
//       //             children: <Widget>[
//       //               /// Drag Handle
//       //               Container(
//       //                 width: 48.0.w,
//       //                 height: 4.0.h,
//       //                 decoration: ShapeDecoration(
//       //                   shape: const StadiumBorder(),
//       //                   color: Colors.grey.shade300,
//       //                 ),
//       //               ),
//       //
//       //               8.0.verticalSpace,
//       //
//       //               /// Title and Expand/Collapse Icon
//       //               Padding(
//       //                 padding: EdgeInsets.symmetric(horizontal: 16.0.w),
//       //                 child: Row(
//       //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       //                   children: <Widget>[
//       //                     Text.rich(
//       //                       style: TextStyle(
//       //                         fontWeight: FontWeight.w500,
//       //                         fontSize: 16.0.sp,
//       //                       ),
//       //                       TextSpan(
//       //                         text: 'Interested Helpers (',
//       //                         children: <InlineSpan>[
//       //                           if (isLoading)
//       //                             WidgetSpan(
//       //                               child: Container(
//       //                                 width: 14.0.w,
//       //                                 height: 14.0.w,
//       //                                 padding: EdgeInsets.symmetric(
//       //                                     horizontal: 1.0.w),
//       //                                 child: CircularProgressIndicator(
//       //                                   color: epicBlue,
//       //                                   strokeWidth: 2.0.w,
//       //                                   strokeCap: StrokeCap.round,
//       //                                   backgroundColor: Theme.of(context)
//       //                                       .colorScheme
//       //                                       .primaryContainer,
//       //                                 ),
//       //                               ),
//       //                             )
//       //                           else
//       //                             TextSpan(text: '7'),
//       //                           TextSpan(text: ')'),
//       //                         ],
//       //                       ),
//       //                     ),
//       //                     IconButton(
//       //                       onPressed: toggleExpandButton,
//       //                       style: IconButton.styleFrom(
//       //                         padding: EdgeInsets.all(6.0.w),
//       //                         minimumSize: Size.zero,
//       //                         foregroundColor: epicBlue,
//       //                         backgroundColor: epicBlueSecondary,
//       //                         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//       //                       ),
//       //                       icon: const Icon(Icons.expand_more),
//       //                     ),
//       //                   ],
//       //                 ),
//       //               ),
//       //
//       //               CustomAnimatedSwitcher(
//       //                 value: expandBottomSheet!,
//       //                 child: Column(
//       //                   children: <Widget>[
//       //                     12.0.verticalSpace,
//       //                     SwiperView(
//       //                       contents: List.generate(5, (_) {
//       //                         final vendor = VendorService(
//       //                           id: 'id',
//       //                           name: 'Agboola Odunayo',
//       //                           rating: 2,
//       //                           totalReviewCount: 123,
//       //                           photoUri:
//       //                               'https://04d8-2c0f-2a80-afe-b310-3c55-9a74-514f-aa75.ngrok-free.app/uploads/5dcd0c97-8d9a-447c-b88e-298af0a425c7_1000021348.jpg',
//       //                           completedJobCount: 23,
//       //                         );
//       //
//       //                         return SwiperContainer(
//       //                           vendor: vendor,
//       //                           onViewProfile: () {},
//       //                           onPost: () {},
//       //                         );
//       //                       }),
//       //                       onViewProfile: (_) {},
//       //                       onPost: (_) {},
//       //                     ),
//       //                     12.0.verticalSpace,
//       //                     if (true) // If there's value
//       //                       SwiperView(
//       //                         contents: List.generate(0, (_) {
//       //                           final a = VendorService(
//       //                             id: 'id',
//       //                             name: 'name',
//       //                             rating: 2,
//       //                             totalReviewCount: 123,
//       //                             photoUri:
//       //                                 'https://04d8-2c0f-2a80-afe-b310-3c55-9a74-514f-aa75.ngrok-free.app/uploads/5dcd0c97-8d9a-447c-b88e-298af0a425c7_1000021348.jpg',
//       //                             completedJobCount: 23,
//       //                           );
//       //
//       //                           return RequestCard(
//       //                             username: username,
//       //                             userImage:
//       //                                 'https://04d8-2c0f-2a80-afe-b310-3c55-9a74-514f-aa75.ngrok-free.app/uploads/5dcd0c97-8d9a-447c-b88e-298af0a425c7_1000021348.jpg',
//       //                             createdAt: DateTime.now(),
//       //                             price: 23500,
//       //                             description: 'description',
//       //                             onIgnore: () {},
//       //                             onAccept: () {},
//       //                             address: 'Some bunch of string',
//       //                             distance: 23,
//       //                           );
//       //                           return RequestCard1(
//       //                             username: username,
//       //                             userImage: a.photoUri,
//       //                             duration: '2.3',
//       //                             address: 'address',
//       //                             distance: '2.3',
//       //                             price: '234',
//       //                             description: 'description',
//       //                             onReject: () {},
//       //                             onAccept: () {},
//       //                           );
//       //                         }),
//       //                         onViewProfile: (_) {},
//       //                         onPost: (_) {},
//       //                       )
//       //                     else if (isLoading) ...[
//       //                       SizedBox.square(
//       //                         dimension: 24.0.h,
//       //                         child: CircularProgressIndicator(
//       //                           color: epicBlue,
//       //                           strokeWidth: 2.5.w,
//       //                           strokeCap: StrokeCap.round,
//       //                           backgroundColor: Theme.of(context)
//       //                               .colorScheme
//       //                               .primaryContainer,
//       //                         ),
//       //                       ),
//       //                       Text(
//       //                         'Searching for interested'
//       //                         '\nhelping neighbor...',
//       //                         textAlign: TextAlign.center,
//       //                         style: TextStyle(
//       //                           fontSize: 14.0.sp,
//       //                         ),
//       //                       ),
//       //                     ] else
//       //                       Text('')
//       //                   ],
//       //                 ),
//       //               ),
//       //             ],
//       //           ),
//       //         ),
//       //       ).animateBaseButton(),
//     );
//   }
// }
