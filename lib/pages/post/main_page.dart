import 'package:flutter/cupertino.dart' hide RefreshCallback;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/num.dart';
import '../../data/enums.dart';
import '../../data/models/offer.dart';
import '../../data/models/orders.dart';
import '../../utils/providers.dart';
import '../order_details/components/animated_status_banner_wrapper.dart';
import '../order_details/components/interested_helpers_view.dart';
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
    this.statusMessage,
    this.onMoreOption,
    required this.onChatUser,
    required this.onCallUser,
    this.imageGridIsExpanded = true,
    required this.onViewDisputeThread,
    required this.toggleImageGridExpansion,
    required this.onOpenMaps,
  });

  final String? profileImage;
  final VendorOrderDetails? extraDetails;
  final String? orderId;
  final String username;
  final DateTime createdOn;
  final num? distance; // Not in response
  final RegularOrderStatus status;
  final String? statusMessage;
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
  final VoidCallback onOpenMaps;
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
    final unreadChatCounts = ref.watch(unreadOrderChatCountProvider);
    final currentUserId = ref.watch(userProfileProvider)?.id;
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
                      service: 'Post request',
                      reference: reference,
                    ),

                  DisputeContainer(
                    dispute: dispute,
                    username: username,
                    currentUserId: currentUserId,
                    onViewDisputeThread: onViewDisputeThread,
                    onChatUser: onChatUser,
                  ),

                  PosterProfileAndContactLayout(
                    userType: isCurrentUserCustomer && !showInterestedHelpers
                        ? 'Helping Neighbor'
                        : showInterestedHelpers
                            ? 'My Request'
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
                    statusMessage: statusMessage,
                    isOnHold: dispute != null,
                    distance: distance,
                    isCurrentUserCustomer: isCurrentUserCustomer,
                    statusDateChanged: createdOn,
                    chatCount: unreadChatCount,
                    // TODO: Replace with real value
                    averageRating: averageRating,
                    onChatUser: onChatUser,
                    onCallUser: onCallUser,
                  ),
                  if (isCurrentUserCustomer &&
                      status.isCompleted &&
                      !(hasReviewed ?? true))
                    ReviewLayout(
                      onReviewOrder: onReviewOrder!,
                    ),

                  if (offer != null)
                    Container(
                      padding: EdgeInsets.all(16.0.w),
                      margin: EdgeInsets.only(bottom: 12.0.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            epicBlue.withValues(alpha: 0.05),
                            epicBlue.withValues(alpha: 0.08),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16.0.r),
                        border: Border.all(
                          color: epicBlue.withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.sp),
                                decoration: BoxDecoration(
                                  color: epicBlue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Icon(
                                  Icons.local_offer_rounded,
                                  size: 20.sp,
                                  color: epicBlue,
                                ),
                              ),
                              12.0.horizontalSpace,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Your Offer to Help',
                                      style: Work4MeTextStyle.postTitle.copyWith(
                                        color: epicBlue,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    2.0.verticalSpace,
                                    Text(
                                      'You\'ve offered to help with this request',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: onMoreOption,
                                icon: const Icon(Icons.more_vert_rounded),
                                style: IconButton.styleFrom(
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  foregroundColor: epicBlue,
                                  padding: EdgeInsets.all(6.0.sp),
                                  minimumSize: Size.zero,
                                  iconSize: 20.0,
                                ),
                              ),
                            ],
                          ),
                          if (offer!.response != null) ...[ 
                            12.0.verticalSpace,
                            Text(
                              offer!.response!,
                              style: Work4MeTextStyle.postContent.copyWith(
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                          12.0.verticalSpace,
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.payments_rounded,
                                  size: 18.sp,
                                  color: epicBlue,
                                ),
                                8.0.horizontalSpace,
                                Text(
                                  offer!.price.toPrice(),
                                  style: Work4MeTextStyle.userName.copyWith(
                                    color: epicBlue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (offer!.attachmentCount > 1) ...[ 
                                  Spacer(),
                                  Icon(
                                    Icons.attach_file_rounded,
                                    size: 16.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                  4.0.horizontalSpace,
                                  Text(
                                    '${offer!.attachmentCount}',
                                    style: Work4MeTextStyle.postFooterAction.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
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
                    onOpenMaps: onOpenMaps,
                  ),
                  if (!status.isPending && !status.isAvailable)
                    PriceLayout(price),

                  (imageUrls != null && imageUrls!.isNotEmpty)
                      ? AttachedImagesLayout(
                          imagesUrl: imageUrls!,
                          imageGridIsExpanded: imageGridIsExpanded,
                          toggleImageGridExpansion: toggleImageGridExpansion,
                        )
                      : !isCurrentUserCustomer &&
                                  (status.isPending || status.isAvailable) ||
                              status.isCompleted
                          ? Padding(
                              padding:
                                  EdgeInsets.only(top: 16.0.h, bottom: 20.0.h),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 16.0.h),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12.0.r),
                                ),
                                child: Center(
                                  child: Text(
                                    'No attachments',
                                    style: TextStyle(
                                      fontSize: 14.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),

                  ///
                  if (!status.isPending && !status.isAvailable) ...[
                    32.0.verticalSpace,
                    if (status.isAccepted && isCurrentUserCustomer)
                      Center(
                        child: Container(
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
                    24.0.verticalSpace,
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
      bottomNavigationBar: expandBottomSheet == null && dispute == null
          ? ActionButton(
              isCurrentUserCustomer: isCurrentUserCustomer,
              status: status,
              price: price,
              onPostOffer: onPostOffer,
              onMarkAsComplete: onMarkAsComplete,
              onMakePayment: onMakePayment,
            )
          : null,
    );
  }
}

class DisputeContainer extends StatelessWidget {
  const DisputeContainer({
    super.key,
    this.dispute,
    required this.username,
    required this.currentUserId,
    required this.onViewDisputeThread,
    required this.onChatUser,
  });

  final String username;
  final Dispute? dispute;
  final String? currentUserId;
  final VoidCallback? onChatUser;
  final VoidCallback onViewDisputeThread;

  @override
  Widget build(BuildContext context) {
    if (dispute == null) return const SizedBox.shrink();

    return AnimatedStatusBannerWrapper(
      icon: Icons.warning,
      color: Colors.amber,
      body: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            _BoldTextSpan('The job is on hold.'),
            const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
            TextSpan(
              text: currentUserId == dispute!.createdById
                  ? 'You reported an issue with this order. An admin will join the chat shortly to help resolve it.'
                  : 'This order has a reported issue. An admin is being notified to assist in resolution.',
            ),
          ],
        ),
      ),
      action: AppButton.outlinedPrimary(
        onPressed: onViewDisputeThread,
        text: 'View Dispute Thread',
      ),
    );
  }
}

class _BoldTextSpan extends WidgetSpan {
  _BoldTextSpan(String text)
      : super(
          alignment: PlaceholderAlignment.middle,
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
}
