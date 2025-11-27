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
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFF8E1),
            const Color(0xFFFFFBF0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFA940).withOpacity(0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2.w,
        children: List.generate(
          5,
          (i) => Icon(
            review.rating >= i + 1 ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 14.sp,
            color: review.rating >= i + 1
                ? const Color(0xFFFFA940)
                : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }

  String _formatDate() {
    final DateTime now = DateTime.now();
    final Duration diff = now.difference(review.createdOn);

    if (diff.inDays >= 30) {
      final months = (diff.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else if (diff.inDays >= 7) {
      final weeks = (diff.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else if (diff.inDays >= 1) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.0.w),
      margin: EdgeInsets.only(bottom: 12.0.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.0.r),
        border: Border.all(
          color: epicBlue.withOpacity(0.06),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: epicBlue.withOpacity(0.08),
            blurRadius: 16,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 2),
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
            SizedBox(height: 16.0.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    epicBlue.withOpacity(0.03),
                    epicBlue.withOpacity(0.06),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: epicBlue.withOpacity(0.12),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: epicBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.format_quote_rounded,
                      size: 18.sp,
                      color: epicBlue.withOpacity(0.6),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      review.comment,
                      style: TextStyle(
                        fontSize: 14.5.spMin,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey.shade800,
                        height: 1.65,
                        letterSpacing: 0.2,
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
