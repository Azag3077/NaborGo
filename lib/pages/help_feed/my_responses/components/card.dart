import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/text.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/text_style_constants.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';
import '../provider.dart';

class ScrollableClippedText extends StatelessWidget {
  const ScrollableClippedText({
    super.key,
    required this.price,
    required this.content,
    required this.datetime,
  });

  final num price;
  final String? content;
  final DateTime datetime;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          spacing: 4.0.w,
          children: <Widget>[
            Icon(
              Icons.arrow_forward,
              size: 18.0.sp,
              color: Colors.grey.shade600,
            ),
            Expanded(
              child: Text(
                'Your response',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  height: 1.0,
                ),
              ),
            ),
            Chip(
              label: Text(price.toPrice()),
              backgroundColor: tileColor,
              padding: EdgeInsets.symmetric(
                horizontal: 6.0.w,
                vertical: 2.0.h,
              ),
              labelPadding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(
                horizontal: -4,
                vertical: -4,
              ),
              labelStyle: TextStyle(
                color: epicBlue,
                fontSize: 12.0.spMin,
              ),
            ),
          ],
        ),
        Text(datetime.toTimeAgoWithShortSuffix(),
            style: Work4MeTextStyle.distanceTimeAgo),
        if (content != null) ...[
          4.0.verticalSpace,
          ReadMoreText(content!,
              triggerMode: ReadMoreTriggerMode.wholeText,
              style: Work4MeTextStyle.postContent.copyWith(height: 1.0)),
        ],
      ],
    );
  }
}

class UserResponseFeedCard extends ConsumerWidget {
  const UserResponseFeedCard(this.feed, {super.key});

  final FeedResponse feed;

  String _getMyResponseStatusLabel(RegularOrderStatus status) {
    switch (status) {
      case RegularOrderStatus.$Pending:
        return "Offer Pending";
      case RegularOrderStatus.$AwaitingPayment:
        return "Awaiting Payment";
      case RegularOrderStatus.$Accepted:
        return "Offer Accepted";
      case RegularOrderStatus.$Started:
        return "In Progress";
      case RegularOrderStatus.$Active:
        return "Active";
      case RegularOrderStatus.$Completed:
        return "Completed";
      case RegularOrderStatus.$Cancelled:
        return "Cancelled";
      case RegularOrderStatus.$Rejected:
        return "Offer Declined";
      default:
        return status.label;
    }
  }
  
  String _getMyResponseStatusSubtext(RegularOrderStatus status) {
    switch (status) {
      case RegularOrderStatus.$Pending:
        return "Waiting for customer to review";
      case RegularOrderStatus.$AwaitingPayment:
        return "Job complete, payment pending";
      case RegularOrderStatus.$Accepted:
        return "You can start the job now";
      case RegularOrderStatus.$Started:
        return "Service in progress";
      case RegularOrderStatus.$Completed:
        return "Job finished successfully";
      case RegularOrderStatus.$Cancelled:
        return "This order was cancelled";
      case RegularOrderStatus.$Rejected:
        return "Customer chose another helper";
      default:
        return "";
    }
  }

  Color _getStatusBannerColor(RegularOrderStatus status) {
    switch (status) {
      case RegularOrderStatus.$Pending:
        return const Color(0xFFFF9800); // Orange for pending review
      case RegularOrderStatus.$Accepted:
        return const Color(0xFF00BCD4); // Cyan for accepted
      case RegularOrderStatus.$Started:
      case RegularOrderStatus.$Active:
        return const Color(0xFF2196F3); // Blue for active/in progress
      case RegularOrderStatus.$AwaitingPayment:
        return const Color(0xFF9C27B0); // Purple for awaiting payment
      case RegularOrderStatus.$Completed:
        return const Color(0xFF4CAF50); // Green for completed
      case RegularOrderStatus.$Cancelled:
      case RegularOrderStatus.$Rejected:
        return const Color(0xFF9E9E9E); // Grey for cancelled/rejected
      default:
        return const Color(0xFF607D8B); // Blue grey fallback
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(myResponseTabProvider.notifier);
    final statusSubtext = _getMyResponseStatusSubtext(feed.status);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => notifier.onPressed(context, feed),
          borderRadius: BorderRadius.circular(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              /// Status Banner at Top - Improved with subtext
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: _getStatusBannerColor(feed.status),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          feed.status == RegularOrderStatus.$Completed
                              ? Icons.check_circle_rounded
                              : feed.status == RegularOrderStatus.$AwaitingPayment
                                  ? Icons.payments_rounded
                                  : feed.status == RegularOrderStatus.$Accepted
                                      ? Icons.handshake_rounded
                                      : feed.status == RegularOrderStatus.$Started
                                          ? Icons.play_circle_rounded
                                          : feed.status == RegularOrderStatus.$Rejected || feed.status == RegularOrderStatus.$Cancelled
                                              ? Icons.cancel_rounded
                                              : Icons.schedule_rounded,
                          size: 18.sp,
                          color: Colors.white,
                        ),
                        8.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getMyResponseStatusLabel(feed.status),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  height: 1.0,
                                ),
                              ),
                              if (statusSubtext.isNotEmpty) ...[
                                2.verticalSpace,
                                Text(
                                  statusSubtext,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Customer Info Row
                    Row(
                      children: <Widget>[
                        ProfileImage(
                          dimension: 40.w,
                          imageUrl: feed.posterPhotoFileUri,
                        ),
                        10.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                feed.posterName,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade900,
                                  height: 1.0,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              4.verticalSpace,
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 12.sp,
                                    color: Colors.grey.shade500,
                                  ),
                                  4.horizontalSpace,
                                  Text(
                                    'Posted ${feed.postCreatedOn.toTimeAgoWithShortSuffix()}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        /// Prominent Price Badge
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [epicBlue, epicBlue.withOpacity(0.8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              BoxShadow(
                                color: epicBlue.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            feed.price.toPrice(),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    14.verticalSpace,

                    /// Request Title - More Prominent
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.assignment_rounded,
                                size: 16.sp,
                                color: Colors.grey.shade700,
                              ),
                              6.horizontalSpace,
                              Text(
                                'Customer Request',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                          8.verticalSpace,
                          Text(
                            feed.postTitle,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade900,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (feed.postContent != null && feed.postContent!.isNotEmpty) ...[
                            6.verticalSpace,
                            Text(
                              feed.postContent!,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: Colors.grey.shade600,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),

                    12.verticalSpace,

                    /// Your Offer Section - Clearer Design
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            epicBlue.withOpacity(0.08),
                            epicBlue.withOpacity(0.04),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: epicBlue.withOpacity(0.25),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(6.r),
                                decoration: BoxDecoration(
                                  color: epicBlue,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Icon(
                                  Icons.volunteer_activism_rounded,
                                  size: 14.sp,
                                  color: Colors.white,
                                ),
                              ),
                              8.horizontalSpace,
                              Text(
                                'Your Offer',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: epicBlue,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.edit_rounded,
                                size: 14.sp,
                                color: epicBlue.withOpacity(0.6),
                              ),
                              4.horizontalSpace,
                              Text(
                                'Tap to view',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: epicBlue.withOpacity(0.7),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          if (feed.response != null && feed.response!.isNotEmpty) ...[
                            8.verticalSpace,
                            Text(
                              feed.response!,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: Colors.grey.shade700,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          6.verticalSpace,
                          Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 11.sp,
                                color: Colors.grey.shade500,
                              ),
                              4.horizontalSpace,
                              Text(
                                'Sent ${feed.createdOn.toTimeAgoWithShortSuffix()}',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

