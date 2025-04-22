import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/text.dart';
import '../../../../../constants/asset_path.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';

class MyResponseCard extends StatelessWidget {
  const MyResponseCard({
    super.key,
    this.onPressed,
    this.onThreeDot,
    this.onAccept,
    this.onChat,
    required this.feed,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onThreeDot;
  final VoidCallback? onAccept;
  final VoidCallback? onChat;
  final UserFeedResponse feed;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressed,
      padding: EdgeInsets.symmetric(
        horizontal: 8.0.w,
        vertical: 2.0.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ProfileImage(
                dimension: 40.0.w,
                // imageUrl: feed.customerPhotoFileUri,
              ),
              8.0.horizontalSpace,
              Expanded(
                child: Row(
                  spacing: 6.0.w,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        feed.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17.0.sp,
                          color: Colors.black,
                          letterSpacing: 0,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 4.0.h),
                      child: Text(
                        feed.createdOn.toTimeAgoWithShortSuffix(),
                        style: TextStyle(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFFB4BBC6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              8.0.horizontalSpace,
              IconButton(
                onPressed: onThreeDot,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: const Color(0xFF2B2B2B),
                  padding: EdgeInsets.all(6.0.sp),
                  minimumSize: Size.zero,
                  iconSize: 20.0,
                ),
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
          4.0.verticalSpace,
          Text(
            'feed.title',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              letterSpacing: 0,
              fontSize: 15.0.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF272727),
            ),
          ),
          // if (feed.content != null)
          //   ReadMoreText(
          //     feed.content!,
          //     triggerMode: ReadMoreTriggerMode.none,
          //     style: TextStyle(
          //       letterSpacing: 0,
          //       fontSize: 15.0.sp,
          //       color: const Color(0xFF272727),
          //       fontWeight: FontWeight.normal,
          //     ),
          //   ),
          Row(
            children: <Widget>[
              Text('data'),
              Text('Price'),
              Spacer(),
              FilledButton(
                onPressed: () {},
                child: Text('Accept help'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
