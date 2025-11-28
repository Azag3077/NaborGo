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
        return 'Waiting for neighbor's response';
      case RegularOrderStatus.$AwaitingPayment:
        return 'Waiting for neighbor's payment';
      default:
        return status.label;
    }
  }

  Color _getStatusBannerColor(RegularOrderStatus status) {
    switch (status) {
      case RegularOrderStatus.$Pending:
        return const Color(0xFF5B8DEF); // Soft blue for pending
      case RegularOrderStatus.$AwaitingPayment:
        return const Color(0xFFFF9800); // Orange for payment
      case RegularOrderStatus.$Completed:
        return const Color(0xFF1AAE6F); // Green for completed
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Started:
        return const Color(0xFF1E63F0); // Blue for active
      default:
        return feed.status.bgColor; // Fallback to original
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(myResponseTabProvider.notifier);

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
              /// Status Banner at Top
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: _getStatusBannerColor(feed.status),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      feed.status == RegularOrderStatus.$Completed
                          ? Icons.check_circle_rounded
                          : feed.status == RegularOrderStatus.$AwaitingPayment
                              ? Icons.payments_rounded
                              : Icons.schedule_rounded,
                      size: 16.sp,
                      color: Colors.white,
                    ),
                    6.horizontalSpace,
                    Text(
                      _getMyResponseStatusLabel(feed.status),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Profile and Info
                    Row(
                      children: <Widget>[
                        ProfileImage(
                          dimension: 44.w,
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
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              2.verticalSpace,
                              Text(
                                'Posted ${feed.postCreatedOn.toTimeAgoWithShortSuffix()}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    12.verticalSpace,

                    /// Title
                    Text(
                      feed.postTitle,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade900,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    /// Content (if any)
                    if (feed.postContent != null && feed.postContent!.isNotEmpty) ...[
                      6.verticalSpace,
                      Text(
                        feed.postContent!,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    16.verticalSpace,

                    /// Your Offer Section with Gradient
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
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: epicBlue.withOpacity(0.2),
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
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Icon(
                                  Icons.volunteer_activism_rounded,
                                  size: 16.sp,
                                  color: Colors.white,
                                ),
                              ),
                              8.horizontalSpace,
                              Text(
                                'Your Offer',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: epicBlue,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                feed.price.toPrice(),
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: epicBlue,
                                ),
                              ),
                            ],
                          ),
                          if (feed.response != null && feed.response!.isNotEmpty) ...[
                            10.verticalSpace,
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                feed.response!,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  color: Colors.grey.shade800,
                                  height: 1.4,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          8.verticalSpace,
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 12.sp,
                                color: Colors.grey.shade500,
                              ),
                              4.horizontalSpace,
                              Text(
                                'Sent ${feed.createdOn.toTimeAgoWithShortSuffix()}',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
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

