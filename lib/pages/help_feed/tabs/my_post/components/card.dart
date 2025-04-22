import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/text.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';
import '../../../../../utils/providers.dart';
import '../provider.dart';

class UserFeedCard extends ConsumerWidget {
  const UserFeedCard(this.feed, {super.key});

  final UserFeed feed;

  Color get statusBackgroundColor {
    switch (feed.status) {
      case FeedStatus.$Pending:
        return const Color(0xFFFFF2B2);
      case FeedStatus.$Active:
        return const Color(0xFF34A852);
      case FeedStatus.$Closed:
        return const Color(0xFF706D74);
    }
  }

  Color get statusForegroundColor {
    switch (feed.status) {
      case FeedStatus.$Pending:
        return const Color(0xFF222222);
      case FeedStatus.$Active:
        return Colors.white;
      case FeedStatus.$Closed:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final notifier = ref.read(myPostTabProvider.notifier);

    return MaterialButton(
      onPressed: () => notifier.onPressed(context, feed),
      padding: EdgeInsets.all(8.0.sp),
      child: Column(
        spacing: 8.0.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            spacing: 8.0.w,
            children: <Widget>[
              ProfileImage(
                dimension: 40.0.w,
                imageUrl: userProfile.photoFileUri,
              ),
              Expanded(
                child: Row(
                  spacing: 10.0.w,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        userProfile.fullname,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17.0.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                          height: 1,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 5.0.h),
                      child: Text(
                        feed.createdOn.toTimeAgoWithShortSuffix(),
                        style: TextStyle(
                          fontSize: 15.0.sp,
                          height: 23 / 16.sp,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFFB4BBC6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Text(
            feed.title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.0.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (feed.content != null)
            ReadMoreText(
              feed.content!,
              triggerMode: ReadMoreTriggerMode.none,
              style: TextStyle(
                fontSize: 15.0.sp,
                height: 20 / 16,
                letterSpacing: 0,
                fontWeight: FontWeight.normal,
              ),
            ),
          Row(
            children: <Widget>[
              IconButton(
                onPressed: () => notifier.onShare(context, feed),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: Colors.grey.shade600,
                  padding: EdgeInsets.all(6.0.sp),
                  minimumSize: Size.zero,
                  iconSize: 20.0,
                ),
                icon: const Icon(Icons.share_outlined),
              ),
              SizedBox(width: 4.0.w),
              Text(
                '${feed.offersCount} Response'
                '${feed.offersCount > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 15.0.sp,
                  letterSpacing: .1,
                  color: const Color(0xFF2B2B2B),
                  fontWeight: FontWeight.normal,
                ),
              ),
              SizedBox(width: 8.0.w),
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: 4.0.h,
                  horizontal: 12.0.w,
                ),
                decoration: BoxDecoration(
                  color: statusBackgroundColor,
                  borderRadius: BorderRadius.circular(30.0.r),
                ),
                child: Text(
                  feed.status.title,
                  style: TextStyle(
                    color: statusForegroundColor,
                    fontWeight: FontWeight.normal,
                    fontSize: 11.0.sp,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => notifier.onThreeDot(context, feed),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
