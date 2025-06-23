import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../data/models/offer.dart';
import '../../../screens/chat/components/profile_image.dart';

class InterestedHelperCard extends StatelessWidget {
  const InterestedHelperCard({
    super.key,
    required this.interestedHelper,
    this.ignoreIsLoading = false,
    this.acceptIsLoading = false,
    required this.onIgnore,
    required this.onAccept,
    required this.onViewProfile,
  });

  final InterestedHelper interestedHelper;
  final bool ignoreIsLoading;
  final bool acceptIsLoading;
  final VoidCallback onIgnore;
  final VoidCallback onAccept;
  final VoidCallback onViewProfile;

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
              ProfileImage(imageUrl: interestedHelper.photoFileUri),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      interestedHelper.name,
                      style: Work4MeTextStyle.userName,
                    ),
                    Row(
                      spacing: 3.0.w,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          interestedHelper.createdOn.timeAgo1(),
                          style: Work4MeTextStyle.distanceTimeAgo,
                        ),
                        SizedBox.square(
                          dimension: 3.0.w,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              shape: const CircleBorder(),
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        Text(
                          interestedHelper.distanceAwayInMetres
                              .formatDistance(),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(interestedHelper.price.toPrice()),
                backgroundColor: tileColor,
                labelStyle: TextStyle(color: epicBlue),
              ),
            ],
          ),
          12.0.verticalSpace,

          /// Description
          if (interestedHelper.response != null) ...[
            ReadMoreText(
              interestedHelper.response!,
              maxLines: 2,
              triggerMode: ReadMoreTriggerMode.wholeText,
              style: Work4MeTextStyle.postTitle,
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
              if (interestedHelper.address != null)
                Expanded(
                  child: Text(
                    interestedHelper.address!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.0.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              8.0.horizontalSpace,
              Icon(
                Icons.map,
                size: 18.0.sp,
                color: Colors.grey,
              ),
              Text(
                interestedHelper.distanceAwayInMetres.formatDistance(),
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
                onPressed: acceptIsLoading || ignoreIsLoading ? null : onIgnore,
                style: ElevatedButton.styleFrom(elevation: 0),
                child: _buildLabel('Ignore', ignoreIsLoading),
              ),
              FilledButton(
                onPressed: acceptIsLoading || ignoreIsLoading ? null : onAccept,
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
