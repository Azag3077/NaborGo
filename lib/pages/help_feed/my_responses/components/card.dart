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
        return 'Waiting for neighbor’s response';
      case RegularOrderStatus.$AwaitingPayment:
        return 'Waiting for neighbor’s payment';
      default:
        return status.label;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(myResponseTabProvider.notifier);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => notifier.onPressed(context, feed),
          borderRadius: BorderRadius.circular(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              /// Status Banner at Top
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: feed.status.bgColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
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
                      size: 14.sp,
                      color: feed.status.fgColor,
                    ),
                    5.horizontalSpace,
                    Text(
                      _getMyResponseStatusLabel(feed.status),
                      style: TextStyle(
                        color: feed.status.fgColor,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Profile and Info
                    Row(
                      children: <Widget>[
                        ProfileImage(
                          dimension: 36.w,
                          imageUrl: feed.posterPhotoFileUri,
                        ),
                        8.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                feed.posterName,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              1.verticalSpace,
                              Text(
                                feed.postCreatedOn.toTimeAgoWithShortSuffix(),
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    8.verticalSpace,

                    /// Title
                    Text(
                      feed.postTitle,
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade900,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    /// Content (if any)
                    if (feed.postContent != null && feed.postContent!.isNotEmpty) ...[
                      4.verticalSpace,
                      Text(
                        feed.postContent!,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.grey.shade600,
                          height: 1.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    10.verticalSpace,

                    /// Your Offer Section - Compact
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(10.w),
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
                          color: epicBlue.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.volunteer_activism_rounded,
                                size: 14.sp,
                                color: epicBlue,
                              ),
                              6.horizontalSpace,
                              Text(
                                'Your Offer',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: epicBlue,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                feed.price.toPrice(),
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  color: epicBlue,
                                ),
                              ),
                            ],
                          ),
                          if (feed.response != null && feed.response!.isNotEmpty) ...[
                            8.verticalSpace,
                            Text(
                              feed.response!,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                color: Colors.grey.shade700,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          6.verticalSpace,
                          Text(
                            'Sent ${feed.createdOn.toTimeAgoWithShortSuffix()}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey.shade500,
                            ),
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

