import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../screens/chat/components/profile_image.dart';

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
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 8.0.h),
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
                ElevatedButton.icon(
                  onPressed: ignoreIsLoading ? null : onIgnore,
                  icon: const Icon(Icons.cancel_outlined),
                  label: _buildLabel('Ignore', ignoreIsLoading),
                ),
                ElevatedButton.icon(
                  onPressed: acceptIsLoading ? null : onAccept,
                  icon: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                  ),
                  label: _buildLabel('Accept', acceptIsLoading),
                  // label: const Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: epicBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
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
