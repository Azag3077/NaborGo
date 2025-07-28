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
import '../../../../../utils/providers.dart';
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
    final userProfile = ref.watch(userProfileProvider)!;
    final notifier = ref.read(myResponseTabProvider.notifier);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 3.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => notifier.onPressed(context, feed),
        borderRadius: BorderRadius.circular(12.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            /// Top Row — Profile, Name, Time, Status
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                ProfileImage(
                  dimension: 36.w,
                  imageUrl: userProfile.photoFileUri,
                ),
                8.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        feed.posterName,
                        style: Work4MeTextStyle.userName,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        feed.postCreatedOn.toTimeAgoWithShortSuffix(),
                        style: Work4MeTextStyle.distanceTimeAgo,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: feed.status.bgColor,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Text(
                    _getMyResponseStatusLabel(feed.status),
                    style: TextStyle(
                      color: feed.status.fgColor,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            6.verticalSpace,

            /// Title
            Text(
              feed.postTitle,
              style: Work4MeTextStyle.postTitle,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),

            /// Content (if any)
            if (feed.postContent != null) ...[
              2.verticalSpace,
              ReadMoreText(
                feed.postContent!,
                maxLines: 3,
                triggerMode: ReadMoreTriggerMode.none,
                style: Work4MeTextStyle.postContent,
              ),
            ],

            /// Divider
            8.verticalSpace,
            Divider(height: 0.5.h, color: Colors.grey.shade200),

            /// Your Response
            6.verticalSpace,
            ScrollableClippedText(
              price: feed.price,
              datetime: feed.createdOn,
              content: feed.response,
            ),
          ],
        ),
      ),
    );
  }
}

