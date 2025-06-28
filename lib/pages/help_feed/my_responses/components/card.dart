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
    return Container(
      // padding: EdgeInsets.fromLTRB(10.0.w, 8.0.h, 10.0.w, 6.0.h),
      // decoration: BoxDecoration(
      //   borderRadius: BorderRadius.circular(8.0),
      //   border: Border.all(color: Colors.grey.shade300),
      // ),
      child: Column(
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
                    fontSize: 14.0.sp,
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
                  fontSize: 12.0.sp,
                ),
              ),
            ],
          ),
          Text(
            datetime.toTimeAgoWithShortSuffix(),
            style: Work4MeTextStyle.distanceTimeAgo
          ),
          if (content != null) ...[
            4.0.verticalSpace,
            ReadMoreText(
              content!,
              triggerMode: ReadMoreTriggerMode.wholeText,
              style: Work4MeTextStyle.postContent.copyWith(height: 1.0)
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

    return MaterialButton(
      onPressed: () => notifier.onPressed(context, feed),
      padding: const EdgeInsets.all(8.0),
      color: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0).r,
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Column(
        spacing: 1.0.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 4.0.w,
              vertical: 2.0.h,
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
                                  style: Work4MeTextStyle.userName,
                                ),
                              ),
                              
                            ],
                          ),
                          Text(
                            feed.postCreatedOn.toTimeAgoWithShortSuffix(),
                            style: Work4MeTextStyle.distanceTimeAgo
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 0.0.w,
                        vertical: 4.0.h,
                      ),
                      decoration: BoxDecoration(
                        color: feed.status.bgColor,
                        borderRadius:
                            BorderRadiusDirectional.circular(5.0.r),
                      ),
                      child: SizedBox(
                        width: 90.w,
                        child: Text(
                          _getMyResponseStatusLabel(feed.status),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: feed.status.fgColor,
                            fontSize: 12.0.sp,
                            height: 1.1,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  feed.postTitle,
                  overflow: TextOverflow.ellipsis,
                  style: Work4MeTextStyle.postTitle
                ),

                /// Description
                if (feed.postContent != null) ...[
                  ReadMoreText(
                    feed.postContent!,
                    maxLines: 3,
                    triggerMode: ReadMoreTriggerMode.wholeText,
                    style: Work4MeTextStyle.postContent
                  ),
                  2.0.verticalSpace,
                ],
              ],
            ),
          ),
          Divider(color: Colors.grey.shade200,),
          ScrollableClippedText(
            price: feed.price,
            datetime: feed.createdOn,
            content: feed.response,
          ),
        ],
      ),
    );
  }
}
