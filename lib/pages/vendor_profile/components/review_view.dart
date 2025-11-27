import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/models/review.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.index,
    required this.review,
  });

  final int index;
  final Review review;

  Widget _buildProfileImage() {
    final int colorIndex = index % Colors.primaries.length;
    final avatarColor = Colors.primaries.elementAt(colorIndex).shade400;

    return Container(
      padding: EdgeInsets.all(2.5.r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(2.r),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: CircleAvatar(
          radius: 20.0.r,
          backgroundColor: avatarColor,
          child: review.profilePic != null
              ? ClipOval(
                  child: ImageLoader(
                    review.profilePic!,
                    fit: BoxFit.cover,
                    width: 40.0.r,
                    height: 40.0.r,
                  ),
                )
              : Text(
                  (review.fullname.isNotEmpty
                          ? review.fullname.substring(0, 1)
                          : '?')
                      .toUpperCase(),
                  style: Work4MeTextStyle.h6Medium.copyWith(
                    color: whiteText,
                    fontSize: 16.sp,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildStars() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0xFFFFA940).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3.w,
        children: [
          ...List.generate(
            5,
            (i) => Icon(
              review.rating >= i + 1 ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 15.sp,
              color: review.rating >= i + 1
                  ? const Color(0xFFFFA940)
                  : Colors.grey.shade400,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            '${review.rating}.0',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFFFA940),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate() {
    final DateTime now = DateTime.now();
    final Duration diff = now.difference(review.createdOn);

    if (diff.inDays >= 1) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.0.w),
      margin: EdgeInsets.only(bottom: 14.0.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0.r),
        border: Border.all(
          color: epicBlue.withOpacity(0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: epicBlue.withOpacity(0.06),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildProfileImage(),
              SizedBox(width: 12.0.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      review.fullname,
                      style: Work4MeTextStyle.body2SemiBold.copyWith(
                        color: Colors.black87,
                        fontSize: 16.sp,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.0.h),
                    Row(
                      children: [
                        _buildStars(),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 14.sp,
                              color: Colors.grey.shade500,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              _formatDate(),
                              style: TextStyle(
                                fontSize: 12.0.spMin,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                  ],
                ),
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            SizedBox(height: 14.0.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: epicBlue.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: epicBlue.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.format_quote_rounded,
                    size: 20.sp,
                    color: epicBlue.withOpacity(0.4),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      review.comment,
                      style: TextStyle(
                        fontSize: 14.0.spMin,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey.shade800,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
