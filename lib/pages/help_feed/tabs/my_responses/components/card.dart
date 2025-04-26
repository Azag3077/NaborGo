import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/datetime.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';
import '../../../../../utils/providers.dart';
import '../provider.dart';

class UserResponseFeedCard extends ConsumerWidget {
  const UserResponseFeedCard(this.feed, {super.key});

  final FeedResponse feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final notifier = ref.read(myResponseTabProvider.notifier);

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
                        feed.createdOn.toTimeAgoWithShortSuffix(),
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
            feed.postTitle,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (feed.postContent != null)
            Text(
              feed.postContent!,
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
                  foregroundColor: Colors.grey.shade600,
                  padding: EdgeInsets.all(6.0.sp),
                  minimumSize: Size.zero,
                  iconSize: 20.0,
                ),
                icon: const Icon(Icons.share_outlined),
              ),
              SizedBox(width: 4.0.w),
              // Text(
              //   '${feed.offersCount} Response'
              //   '${feed.offersCount > 1 ? 's' : ''}',
              //   style: TextStyle(
              //     color: const Color(0xFF8D8A90),
              //     fontSize: 16.0.sp,
              //     fontWeight: FontWeight.normal,
              //   ),
              // ),
              // SizedBox(width: 8.0.w),
              // Text(feed.state.toString()),
              // const Spacer(),
              // IconButton(
              //   onPressed: () => notifier.onThreeDot(context, feed),
              //   style: IconButton.styleFrom(
              //     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              //   ),
              //   icon: const Icon(Icons.more_vert),
              // ),
            ],
          ),
        ],
      ),
    );
  }
}
