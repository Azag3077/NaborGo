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

    return CircleAvatar(
      radius: 18.0,
      backgroundColor: Colors.primaries.elementAt(colorIndex).shade400,
      child: review.profilePic != null
          ? ClipOval(
              child: ImageLoader(
                review.profilePic!,
                fit: BoxFit.cover,
                width: 36.0,
                height: 36.0,
              ),
            )
          : Text(
              (review.fullname.isNotEmpty
                      ? review.fullname.substring(0, 1)
                      : '?')
                  .toUpperCase(),
              style: Work4MeTextStyle.h6Medium.copyWith(color: whiteText),
            ),
    );
  }

  Widget _buildStars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          Icons.star,
          size: 14.sp,
          color: review.rating >= i + 1
              ? const Color(0xFFF9B400) // richer gold
              : Colors.grey.shade300, 
        ),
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
      padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 12.0.h),
      margin: EdgeInsets.only(bottom: 16.0.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildProfileImage(),
          SizedBox(width: 10.0.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        review.fullname,
                        style: Work4MeTextStyle.body2SemiBold.copyWith(
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      _formatDate(),
                      style: TextStyle(
                        fontSize: 11.0.spMin,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.0.h),
                _buildStars(),

                if (review.comment.isNotEmpty) ...[
                  SizedBox(height: 8.0.h),

                  Container(
                    margin: EdgeInsets.only(left: 6.0.w),
                    padding: EdgeInsets.only(left: 8.0.w),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: Colors.grey.shade300,
                          width: 2.0,
                        ),
                      ),
                    ),
                    child: Text(
                      review.comment,
                      style: TextStyle(
                        fontSize: 14.0.spMin,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey.shade800,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
