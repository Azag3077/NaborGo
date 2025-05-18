import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/text.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';
import '../../../../../utils/providers.dart';
import '../provider.dart';

class ScrollableClippedText extends StatelessWidget {
  const ScrollableClippedText({
    super.key,
    required this.price,
    required this.imageUrl,
    required this.content,
    required this.datetime,
  });

  final num price;
  final String? imageUrl;
  final String? content;
  final DateTime datetime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10.0.w, 8.0.h, 10.0.w, 6.0.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            spacing: 8.0.w,
            children: <Widget>[
              ProfileImage(
                dimension: 40.0.w,
                imageUrl: imageUrl,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Your response',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.0.sp,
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
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: const VisualDensity(
                            horizontal: -4,
                            vertical: -4,
                          ),
                          labelStyle: TextStyle(
                            color: epicBlue,
                            fontSize: 12.0.sp,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      datetime.toTimeAgoWithShortSuffix(),
                      style: TextStyle(
                        fontWeight: FontWeight.normal,
                        color: Colors.grey.shade500,
                        fontSize: 12.0.sp,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (content != null) ...[
            4.0.verticalSpace,
            ReadMoreText(
              content!,
              triggerMode: ReadMoreTriggerMode.wholeText,
              style: TextStyle(
                fontSize: 13.0.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class UserResponseFeedCard extends ConsumerWidget {
  const UserResponseFeedCard(this.feed, {super.key});

  final FeedResponse feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final notifier = ref.read(myResponseTabProvider.notifier);

    return MaterialButton(
      onPressed: () => notifier.onPressed(context, feed),
      padding: const EdgeInsets.all(8.0),
      color: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        spacing: 4.0.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 8.0.w,
              vertical: 8.0.h,
            ),
            child: Column(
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  feed.posterName,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 18.0.sp),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.0.w,
                                  vertical: 2.0.h,
                                ),
                                decoration: BoxDecoration(
                                  color: feed.status.bgColor,
                                  borderRadius:
                                      BorderRadiusDirectional.circular(5.0.r),
                                ),
                                child: Text(
                                  feed.status.label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: feed.status.fgColor,
                                    fontSize: 12.0.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            feed.postCreatedOn.toTimeAgoWithShortSuffix(),
                            style: TextStyle(
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.normal,
                              color: const Color(0xFFB4BBC6),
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

                /// Description
                if (feed.postContent != null) ...[
                  ReadMoreText(
                    feed.postContent!,
                    maxLines: 3,
                    triggerMode: ReadMoreTriggerMode.wholeText,
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      wordSpacing: 1,
                      letterSpacing: .5,
                      fontSize: 15.0.sp,
                    ),
                  ),
                  2.0.verticalSpace,
                ],
              ],
            ),
          ),
          ScrollableClippedText(
            price: feed.price,
            datetime: feed.createdOn,
            imageUrl: feed.photoFileUri,
            content: feed.response,
          ),
        ],
      ),
    );
  }
}
