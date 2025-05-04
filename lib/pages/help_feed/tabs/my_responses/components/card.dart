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
      padding: EdgeInsets.fromLTRB(10.0.w, 8.0.h, 10.0.w, 4.0.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0.r),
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
                              fontSize: 18.0.sp,
                              height: 1.0,
                            ),
                          ),
                        ),
                        // if (false)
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
                        fontSize: 14.0.sp,
                        height: 1.0,
                        fontWeight: FontWeight.normal,
                        color: const Color(0xFFB4BBC6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (content != null)
            ReadMoreText(
              content!,
              triggerMode: ReadMoreTriggerMode.wholeText,
              style: TextStyle(
                fontSize: 14.0.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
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
      padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 8.0.h),
      color: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
        side: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        spacing: 4.0.h,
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
                            userProfile.fullname,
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
                      feed.createdOn.toTimeAgoWithShortSuffix(),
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

          8.0.verticalSpace,
          if (feed.response != null)
            ScrollableClippedText(
              price: 12121,
              datetime: feed.createdOn,
              imageUrl: feed.photoFileUri,
              // content: feed.response!,
              content: 'Absolutely — take your time! Just let me know '
                  "when you're ready, and I’ll help you build a clean "
                  'and professional Flutter Web portfolio step by step. '
                  "👨‍💻 Is there anything else you'd like to "
                  'work on or talk about in the meantime?',
            ),

          // if (feed.response != null)
          //   ReadMoreText(
          //     feed.response!,
          //     maxLines: 2,
          //     triggerMode: ReadMoreTriggerMode.wholeText,
          //     style: TextStyle(
          //       color: Colors.grey.shade800,
          //       wordSpacing: 1,
          //       letterSpacing: .5,
          //       fontSize: 15.0.sp,
          //     ),
          //   ),

          // Text('Posted: ${feed.createdOn.toMonDayAndTime}'),
          // Text('Your offer: ${feed.createdOn.toMonDayAndTime}')
        ],
      ),
    );
  }
}

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.username,
    required this.userImage,
    required this.createdAt,
    required this.address,
    this.distance,
    required this.price,
    required this.description,
    this.ignoreIsLoading = false,
    this.acceptIsLoading = false,
    required this.onIgnore,
    required this.onAccept,
  });

  final String username;
  final String userImage;
  final DateTime createdAt;
  final String address;
  final num? distance;
  final num price;
  final String? description;
  final bool ignoreIsLoading;
  final bool acceptIsLoading;
  final VoidCallback onIgnore;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 8.0.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0.r),
        border: Border.all(
          color: Colors.grey.shade400,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          /// Header: User image + name + duration
          Row(
            spacing: 8.0.w,
            children: <Widget>[
              ProfileImage(imageUrl: userImage),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      username,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      createdAt.timeAgo1(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(price.toPrice()),
                backgroundColor: tileColor,
                labelStyle: TextStyle(color: epicBlue),
              ),
            ],
          ),
          12.0.verticalSpace,

          /// Description
          if (description != null) ...[
            ReadMoreText(
              description!,
              maxLines: 2,
              triggerMode: ReadMoreTriggerMode.wholeText,
              style: TextStyle(
                color: Colors.grey.shade800,
                wordSpacing: 1,
                letterSpacing: .5,
                fontSize: 15.0.sp,
              ),
            ),
            12.0.verticalSpace,
          ],

          /// Address & distance
          Row(
            spacing: 2.0.w,
            children: <Widget>[
              Icon(
                Icons.location_on_outlined,
                color: Colors.grey,
                size: 18.0.sp,
              ),
              Expanded(
                child: Text(
                  address,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.0.sp,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
              if (distance != null) const SizedBox(width: 8),
              Icon(
                Icons.map,
                size: 18.0.sp,
                color: Colors.grey,
              ),
              Text(
                distance!.formatDistance(),
                style: TextStyle(
                  fontSize: 12.0.sp,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          /// Accept Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              ElevatedButton(
                onPressed: ignoreIsLoading ? null : onIgnore,
                style: ElevatedButton.styleFrom(elevation: 0),
                child: _buildLabel('Ignore', ignoreIsLoading),
              ),
              FilledButton(
                onPressed: acceptIsLoading ? null : onAccept,
                style: ElevatedButton.styleFrom(backgroundColor: epicBlue),
                child: _buildLabel('Accept', acceptIsLoading),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, bool isLoading) {
    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0.w),
        child: const SizedBox.square(
          dimension: 12.0,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
          ),
        ),
      );
    }

    return Text(text);
  }
}
