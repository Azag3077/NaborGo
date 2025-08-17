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
                      service: title,
                      reference: reference,
                    ),

                  if (status.isStarted)
                    DisputeContainer(
                      dispute: dispute,
                      username: username,
                      currentUserId: currentUserId,
                      onViewDisputeThread: onViewDisputeThread,
                      onChatUser: onChatUser,
                    ),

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
                    isOnHold: dispute != null,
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

                  ///
                  if (!status.isPending && !status.isAvailable) ...[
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

                  if (extraDetails != null)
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
    late final Text body;
    Color color = epicBlue;
    Color? bgColor;
    Widget base = .0.verticalSpace;
    IconData? icon;

    if (dispute != null) {
      color = Colors.amber;
      icon = Icons.warning;
      body = Text.rich(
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
      );

      base = AppButton.outlinedPrimary(
        onPressed: onViewDisputeThread,
        text: 'View Dispute Thread',
      );
    } else {
      color = const Color(0xFF30734B);
      bgColor = const Color(0xFFDAF5E1);
      icon = Icons.play_circle;
      body = Text.rich(
        TextSpan(
          children: <InlineSpan>[
            _BoldTextSpan('Your job is now in progress.'),
            const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
            _BoldTextSpan(username),
            const TextSpan(text: ' started cleaning at 135 pm'),
          ],
        ),
      );

      base = AppButton.outlinedPrimary(
        onPressed: onChatUser,
        text: 'Chat with $username',
      );
    }

    return AnimatedStatusBannerWrapper(
      icon: icon,
      color: color,
      bgColor: bgColor,
      body: body,
      action: base,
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
