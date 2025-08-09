import 'package:flutter/cupertino.dart' hide RefreshCallback;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/animated_widgets.dart';
import '../../components/app_buttons.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/num.dart';
import '../../data/enums.dart';
import '../../data/models/offer.dart';
import '../../data/models/orders.dart';
import '../../utils/providers.dart';
import '../order_details/components/interested_helpers_view.dart';
import '../order_details/components/shared_detail_layout.dart';
import '../order_details/regular/customer/unread_chat_count_notifier.dart';
import '../post_and_regular_order_details/components/progress_indicator.dart';
import '../post_and_regular_order_details/layouts/layouts.dart';
import 'components/base_button.dart';

class MainDetailsPage extends ConsumerWidget {
  const MainDetailsPage({
    super.key,
    required this.profileImage,
    this.extraDetails,
    required this.username,
    required this.createdOn,
    this.distance,
    required this.status,
    required this.title,
    required this.content,
    this.address,
    this.reference,
    this.averageRating,
    this.dispute,
    this.hasReviewed = false,
    this.orderId,
    required this.imageUrls,

    /// For customers with pending status
    this.interestedHelpers,
    this.selectedOfferId,
    this.isAcceptingOffer,
    this.onAcceptOffer,
    this.onIgnoreOffer,
    this.onOfferProfile,
    this.showInterestedHelpers = false,

    ///
    required this.price,
    this.acceptedDate,
    this.expandBottomSheet,
    this.offer,
    required this.isLoading,
    required this.isCurrentUserCustomer,
    required this.isLoadingSilently,
    required this.onRefresh,
    this.onPostOffer,
    this.onMarkAsComplete,
    this.onMakePayment,
    this.onReviewOrder,
    this.onReportIssue,
    this.onEdit,
    this.onMoreOption,
    required this.onChatUser,
    required this.onCallUser,
    this.imageGridIsExpanded = true,
    required this.onViewDisputeThread,
    required this.toggleImageGridExpansion,
  });

  final String? profileImage;
  final VendorOrderDetails? extraDetails;
  final String? orderId;
  final String username;
  final DateTime createdOn;
  final num? distance; // Not in response
  final RegularOrderStatus status;
  final String title;
  final bool? hasReviewed;
  final Offer? offer;
  final String? content; // Not in order
  final String? address; // Not in community, response and order
  final String? reference; // Not in community, response and order
  final double? averageRating; // Not in community, response and order
  final Dispute? dispute; // Not in community, response and order
  final List<String>? imageUrls; // Not in response and order
  final bool imageGridIsExpanded;
  final VoidCallback toggleImageGridExpansion;
  final VoidCallback onViewDisputeThread;

  /// For customers with pending status
  final List<InterestedHelper>? interestedHelpers;
  final bool showInterestedHelpers;
  final int? selectedOfferId;
  final bool? isAcceptingOffer;
  final ValueChanged<int>? onAcceptOffer;
  final ValueChanged<int>? onIgnoreOffer;
  final ValueChanged<InterestedHelper>? onOfferProfile;

  final num? price; // Not in community, response and order
  final DateTime? acceptedDate; // Not in community and response and order
  final bool? expandBottomSheet;
  final bool isLoading;
  final bool isCurrentUserCustomer;
  final bool isLoadingSilently;
  final VoidCallback? onPostOffer;
  final VoidCallback? onMarkAsComplete;
  final VoidCallback? onMakePayment;
  final VoidCallback? onReviewOrder;
  final VoidCallback? onReportIssue;
  final VoidCallback? onChatUser;
  final VoidCallback? onCallUser;
  final VoidCallback? onEdit;
  final VoidCallback? onMoreOption;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(userProfileProvider)!.id;

    // final isSilentlyReloading =
    // ref.watch(isSilentlyReloadingStateProvider(orderId));

    final unreadChatCounts = ref.watch(unreadOrderChatCountProvider);
    final unreadChatCount = unreadChatCounts[orderId] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        actions: <Widget>[
          if (status.isPending || status.isAvailable)
            IconButton(
              onPressed: onMoreOption,
              icon: const Icon(Icons.more_vert),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          SilentlyReloadingProgressIndicator(isLoadingSilently),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefresh,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 32.0.h),
                children: <Widget>[
                  /// Poster Profile, Post Description, DateTime and Address
                  if (!status.isAvailable &&
                      !status.isPending &&
                      !status.isLost)
                    ServiceAndReferenceLayout(
                      service: title,
                      reference: reference,
                    ),

                  // if (!isSilentlyReloading)
                  // if (orderId != null)
                  //   VendorRegularOrderStatusBanner(
                  //     orderId: orderId!,
                  //     details: extraDetails!,
                  //     username: username,
                  //     status: status,
                  //     currentUserId: currentUserId,
                  //     // isAccepting: isAccepting,
                  //     // isCanceling: isCanceling,
                  //     // isConfirmingProgress: isConfirmingProgress,
                  //     // isReportingNotStarted: isReportingNotStarted,
                  //     isAccepting: false,
                  //     isCanceling: false,
                  //     isConfirmingProgress: false,
                  //     isReportingNotStarted: false,
                  //     // onAcceptPrice: () => notifier.onAcceptPrice(context),
                  //     // onCancelOrder: () => notifier.onCancelOrder(context),
                  //     // onProposePrice: () => notifier.onProposePrice(context),
                  //     // onChatUser: () => notifier.onChatUser(context),
                  //     onAcceptPrice: () {},
                  //     onAcceptOrder: () {},
                  //     onCancelOrder: () {},
                  //     onProposePrice: () {},
                  //     onChatUser: () {},
                  //     // onViewDisputeThread: () =>
                  //     //     notifier.onViewDisputeThread(context),
                  //     onViewDisputeThread: () {},
                  //     // onConfirmInProgress: () =>
                  //     //     notifier.onConfirmInProgress(context),
                  //     onConfirmInProgress: () {},
                  //     // onServiceHasStarted: () =>
                  //     //     notifier.onServiceHasStarted(context),
                  //     onServiceHasStarted: () {},
                  //   ),

                  // /// 📋 Profile & Contact Row
                  // if (!isCurrentUserCustomer ||
                  //     !status.isAvailable &&
                  //         !status.isPending &&
                  //         !status.isLost)
                    PosterProfileAndContactLayout(
                      userType: isCurrentUserCustomer
                          ? 'Helping Neighbor'
                          : 'Poster Details',
                      imageUrl: profileImage,
                      username: username,
                      showStatus: !isLoading,
                      showContactIcons: onChatUser != null &&
                          onChatUser != null &&
                          !status.isPending &&
                          !status.isAvailable &&
                          !status.isLost &&
                          dispute == null,
                      status: status,
                      statusDateChanged: createdOn,
                      chatCount: unreadChatCount,
                      // TODO: Replace with real value
                      averageRating: averageRating,
                      onChatUser: onChatUser,
                      onCallUser: onCallUser,
                    ),
                  // ProfileAndContactRow(
                  //   orderId: orderId,
                  //   userType: isCurrentUserCustomer
                  //       ? 'Helping Neighbor'
                  //       : 'Poster Details',
                  //   imageUrl: profileImage,
                  //   username: username,
                  //   averageRating: averageRating,
                  //   showStatus: !isLoading,
                  //   distance: distance,
                  //   status: status,
                  //   statusDateChanged: createdOn,
                  //   showContactIcons: onChatUser != null &&
                  //       onChatUser != null &&
                  //       !status.isPending &&
                  //       !status.isAvailable &&
                  //       !status.isLost &&
                  //       dispute == null,
                  //   onChatUser: onChatUser,
                  //   onCallUser: onCallUser,
                  // ),
                  // 8.0.verticalSpace,
                  // Divider(height: 18.0.h),

                  if (offer != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                      margin: EdgeInsets.only(bottom: 12.0.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0.r),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          12.0.verticalSpace,
                          Text('Your Offer', style: Work4MeTextStyle.postTitle),
                          if (offer!.response != null)
                            Text(
                              offer!.response!,
                              style: Work4MeTextStyle.postContent,
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                offer!.price.toPrice(),
                                style: Work4MeTextStyle.userName,
                              ),
                              if (offer!.attachmentCount > 1)
                                Text(
                                  '${offer!.attachmentCount} '
                                  'attachment${offer!.attachmentCount > 1 ? 's' : ''}',
                                  style: Work4MeTextStyle.postFooterAction,
                                ),
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.more_horiz),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  foregroundColor: const Color(0xFF2B2B2B),
                                  padding: EdgeInsets.all(6.0.sp),
                                  minimumSize: Size.zero,
                                  iconSize: 20.0,
                                ),
                              ),
                            ],
                          ),
                          6.0.verticalSpace,
                        ],
                      ),
                    ),

                  TaskDescriptionLayout(
                    title: title,
                    content: content,
                    onEdit:
                        status.isPending || status.isAvailable ? onEdit : null,
                  ),
                  TaskDateAndTimeLayout(createdOn),
                  TaskLocationLayout(
                    title:
                        isCurrentUserCustomer ? 'My Location' : 'Job Location',
                    address: address,
                    onOpenMaps: () {},
                    // onOpenMaps: () => mainNotifier
                    //     .openUserAddressOnMap(details!.customerAddress),
                  ),
                  if (!status.isPending && !status.isAvailable) PriceLayout(price),

                  (imageUrls != null && imageUrls!.isNotEmpty)
                    ? AttachedImagesLayout(
                        imagesUrl: imageUrls!,
                        imageGridIsExpanded: imageGridIsExpanded,
                        toggleImageGridExpansion: toggleImageGridExpansion,
                      )
                    : !isCurrentUserCustomer && (status.isPending || status.isAvailable) || status.isCompleted
                        ? Padding(
                            padding: EdgeInsets.only(top: 16.0.h, bottom: 20.0.h),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 24.0.h),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12.0.r),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 40.0,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                  8.0.verticalSpace,
                                  Text(
                                    'No media attached for this help request.',
                                    style: TextStyle(
                                      fontSize: 14.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF7E7E7E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),


                  /// 📋 Request Details
                  // SharedDetailLayout(
                  //   username: username,
                  //   currentUserId: currentUserId,
                  //   title: title,
                  //   content: content,
                  //   address: address,
                  //   createdOn: createdOn,
                  //   fileUris: imageUrls ?? [],
                  //   dispute: dispute,
                  //   isLoading: isLoading,
                  //   isCurrentUserCustomer: isCurrentUserCustomer,
                  //   status: status,
                  //   imageGridIsExpanded: imageGridIsExpanded,
                  //   onViewDisputeThread: onViewDisputeThread,
                  //   toggleImageGridExpansion: toggleImageGridExpansion,
                  //   onEdit:
                  //       status.isPending || status.isAvailable ? onEdit : null,
                  // ),

                  ///
                  if (!status.isPending && !status.isAvailable) ...[
                    // 8.0.verticalSpace,
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //   children: <Widget>[
                    //     Text(
                    //       'Total cost',
                    //       style: TextStyle(
                    //         fontWeight: FontWeight.w500,
                    //         fontSize: 16.0.spMin,
                    //         color: const Color(0xFF222222),
                    //       ),
                    //     ),
                    //     CustomAnimatedSwitcher(
                    //       value: price != null,
                    //       axis: Axis.horizontal,
                    //       placeholder: Padding(
                    //         padding: EdgeInsets.symmetric(
                    //           horizontal: 8.0.w,
                    //           vertical: 2.0.h,
                    //         ),
                    //         child: SizedBox.square(
                    //           dimension: 14.0.w,
                    //           child: CircularProgressIndicator(
                    //             color: epicBlue,
                    //             strokeWidth: 2.0.w,
                    //             strokeCap: StrokeCap.round,
                    //             backgroundColor: epicBlueSecondary,
                    //           ),
                    //         ),
                    //       ),
                    //       child: Text(
                    //         price?.toPrice() ?? '',
                    //         style: TextStyle(
                    //           fontWeight: FontWeight.w500,
                    //           fontSize: 16.0.spMin,
                    //           color: const Color(0xFF222222),
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    // 8.0.verticalSpace,
                    // const Divider(),
                    32.0.verticalSpace,
                    if (status.isAccepted && isCurrentUserCustomer)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.0.w,
                          vertical: 8.0.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0.r),
                          color: tileColor,
                        ),
                        child: Row(
                          spacing: 4.0.w,
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              CupertinoIcons.check_mark_circled_solid,
                              color: epicBlue,
                              size: 18.0,
                            ),
                            Flexible(
                              child: Text(
                                '$username is currently helping you',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                  fontSize: 13.0.spMin,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  if (showInterestedHelpers)
                    InterestedHelpersView(
                      isLoading: isLoading,
                      onRefresh: onRefresh,
                      interestedUsers: interestedHelpers,
                      selectedOfferId: selectedOfferId,
                      isAcceptingOffer: isAcceptingOffer,
                      onAcceptOffer: onAcceptOffer!,
                      onIgnoreOffer: onIgnoreOffer!,
                      onOfferProfile: onOfferProfile!,
                    ),

                  if ((status.isAccepted || status.isAwaitingPayment) &&
                      dispute == null) ...[
                    32.0.verticalSpace,
                    Center(
                      child: Text(
                        'Having issue with this order?',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    8.0.verticalSpace,
                    Center(
                      child: AppButton.outlinedPrimary(
                        text: 'Report a Problem',
                        onPressed: onReportIssue,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: expandBottomSheet == null
          ? ActionButton(
              isCurrentUserCustomer: isCurrentUserCustomer,
              status: status,
              price: price,
              onPostOffer: onPostOffer,
              onMarkAsComplete: onMarkAsComplete,
              onMakePayment: onMakePayment,
              onReviewOrder: onReviewOrder,
            )
          : null,
      // bottomSheet: expandBottomSheet == null
      //     ? null
      //     : SafeArea(
      //         child: Container(
      //           width: double.infinity,
      //           padding: EdgeInsets.symmetric(vertical: 16.0.h),
      //           decoration: BoxDecoration(
      //             color: Colors.white,
      //             borderRadius: BorderRadius.vertical(
      //               top: Radius.circular(30.0.r),
      //             ),
      //             boxShadow: <BoxShadow>[
      //               BoxShadow(
      //                 color: Colors.black.withValues(alpha: .1),
      //                 offset: Offset(0, -1.0.h),
      //                 spreadRadius: 1.0.r,
      //                 blurRadius: 3.0.r,
      //               ),
      //             ],
      //           ),
      //           child: Column(
      //             mainAxisSize: MainAxisSize.min,
      //             children: <Widget>[
      //               /// Drag Handle
      //               Container(
      //                 width: 48.0.w,
      //                 height: 4.0.h,
      //                 decoration: ShapeDecoration(
      //                   shape: const StadiumBorder(),
      //                   color: Colors.grey.shade300,
      //                 ),
      //               ),
      //
      //               8.0.verticalSpace,
      //
      //               /// Title and Expand/Collapse Icon
      //               Padding(
      //                 padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      //                 child: Row(
      //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                   children: <Widget>[
      //                     Text.rich(
      //                       style: TextStyle(
      //                         fontWeight: FontWeight.w500,
      //                         fontSize: 16.0.spMin,
      //                       ),
      //                       TextSpan(
      //                         text: 'Interested Helpers (',
      //                         children: <InlineSpan>[
      //                           if (isLoading)
      //                             WidgetSpan(
      //                               child: Container(
      //                                 width: 14.0.w,
      //                                 height: 14.0.w,
      //                                 padding: EdgeInsets.symmetric(
      //                                     horizontal: 1.0.w),
      //                                 child: CircularProgressIndicator(
      //                                   color: epicBlue,
      //                                   strokeWidth: 2.0.w,
      //                                   strokeCap: StrokeCap.round,
      //                                   backgroundColor: Theme.of(context)
      //                                       .colorScheme
      //                                       .primaryContainer,
      //                                 ),
      //                               ),
      //                             )
      //                           else
      //                             TextSpan(text: '7'),
      //                           TextSpan(text: ')'),
      //                         ],
      //                       ),
      //                     ),
      //                     IconButton(
      //                       onPressed: toggleExpandButton,
      //                       style: IconButton.styleFrom(
      //                         padding: EdgeInsets.all(6.0.w),
      //                         minimumSize: Size.zero,
      //                         foregroundColor: epicBlue,
      //                         backgroundColor: epicBlueSecondary,
      //                         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      //                       ),
      //                       icon: const Icon(Icons.expand_more),
      //                     ),
      //                   ],
      //                 ),
      //               ),
      //
      //               CustomAnimatedSwitcher(
      //                 value: expandBottomSheet!,
      //                 child: Column(
      //                   children: <Widget>[
      //                     12.0.verticalSpace,
      //                     SwiperView(
      //                       contents: List.generate(5, (_) {
      //                         final vendor = VendorService(
      //                           id: 'id',
      //                           name: 'Agboola Odunayo',
      //                           rating: 2,
      //                           totalReviewCount: 123,
      //                           photoUri:
      //                               'https://04d8-2c0f-2a80-afe-b310-3c55-9a74-514f-aa75.ngrok-free.app/uploads/5dcd0c97-8d9a-447c-b88e-298af0a425c7_1000021348.jpg',
      //                           completedJobCount: 23,
      //                         );
      //
      //                         return SwiperContainer(
      //                           vendor: vendor,
      //                           onViewProfile: () {},
      //                           onPost: () {},
      //                         );
      //                       }),
      //                       onViewProfile: (_) {},
      //                       onPost: (_) {},
      //                     ),
      //                     12.0.verticalSpace,
      //                     if (true) // If there's value
      //                       SwiperView(
      //                         contents: List.generate(0, (_) {
      //                           final a = VendorService(
      //                             id: 'id',
      //                             name: 'name',
      //                             rating: 2,
      //                             totalReviewCount: 123,
      //                             photoUri:
      //                                 'https://04d8-2c0f-2a80-afe-b310-3c55-9a74-514f-aa75.ngrok-free.app/uploads/5dcd0c97-8d9a-447c-b88e-298af0a425c7_1000021348.jpg',
      //                             completedJobCount: 23,
      //                           );
      //
      //                           return RequestCard(
      //                             username: username,
      //                             userImage:
      //                                 'https://04d8-2c0f-2a80-afe-b310-3c55-9a74-514f-aa75.ngrok-free.app/uploads/5dcd0c97-8d9a-447c-b88e-298af0a425c7_1000021348.jpg',
      //                             createdAt: DateTime.now(),
      //                             price: 23500,
      //                             description: 'description',
      //                             onIgnore: () {},
      //                             onAccept: () {},
      //                             address: 'Some bunch of string',
      //                             distance: 23,
      //                           );
      //                           return RequestCard1(
      //                             username: username,
      //                             userImage: a.photoUri,
      //                             duration: '2.3',
      //                             address: 'address',
      //                             distance: '2.3',
      //                             price: '234',
      //                             description: 'description',
      //                             onReject: () {},
      //                             onAccept: () {},
      //                           );
      //                         }),
      //                         onViewProfile: (_) {},
      //                         onPost: (_) {},
      //                       )
      //                     else if (isLoading) ...[
      //                       SizedBox.square(
      //                         dimension: 24.0.h,
      //                         child: CircularProgressIndicator(
      //                           color: epicBlue,
      //                           strokeWidth: 2.5.w,
      //                           strokeCap: StrokeCap.round,
      //                           backgroundColor: Theme.of(context)
      //                               .colorScheme
      //                               .primaryContainer,
      //                         ),
      //                       ),
      //                       Text(
      //                         'Searching for interested'
      //                         '\nhelping neighbor...',
      //                         textAlign: TextAlign.center,
      //                         style: TextStyle(
      //                           fontSize: 14.0.spMin,
      //                         ),
      //                       ),
      //                     ] else
      //                       Text('')
      //                   ],
      //                 ),
      //               ),
      //             ],
      //           ),
      //         ),
      //       ).animateBaseButton(),
    );
  }
}
