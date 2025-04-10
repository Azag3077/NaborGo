import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/datetime.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';
import '../../../../../utils/providers.dart';
import '../provider.dart';

class UserFeedCard extends ConsumerWidget {
  const UserFeedCard(this.feed, {super.key});

  final UserFeed feed;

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
                  spacing: 4.0.w,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        userProfile.fullname,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 18.0.sp),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 5.0.h),
                      child: Text(
                        feed.createdOn.timeAgo(),
                        style: TextStyle(
                          fontSize: 14.0.sp,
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
              fontSize: 16.0.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (feed.content != null)
            Text(
              feed.content!,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.0.sp,
                fontWeight: FontWeight.normal,
              ),
            ),
          2.0.verticalSpace,
          Row(
            children: <Widget>[
              IconButton(
                onPressed: () => notifier.onShare(context, feed),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  iconSize: 20.0.sp,
                ),
                icon: const Icon(Icons.share),
              ),
              SizedBox(width: 4.0.w),
              Text(
                '${feed.offersCount} Response'
                '${feed.offersCount > 1 ? 's' : ''}',
                style: TextStyle(
                  color: const Color(0xFF8D8A90),
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.normal,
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
