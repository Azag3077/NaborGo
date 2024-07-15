import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../models/review.dart';

class ReviewsTab extends StatelessWidget {
  const ReviewsTab({
    super.key,
    required this.reviews,
  });
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: reviews.length,
      separatorBuilder: (_, __) => SizedBox(height: 16.0.h),
      itemBuilder: (context, index) {
        final review = reviews[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _buildProfileImage(review),
                SizedBox(width: 8.0.w),
                Expanded(
                  child: Text(
                    review.fullname,
                    style: Work4MeTextStyle.body2SemiBold,
                  ),
                ),
                ...List.generate(
                  5,
                  (index) => Icon(
                    Icons.star,
                    size: 16.sp,
                    color: review.rating >= index + 1
                        ? starFillColor
                        : starHintColor,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(review.comment),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileImage(Review review) {
    return CircleAvatar(
      backgroundColor: profilePicBgColor,
      child: review.profilePic != null
          ? Image.asset(review.profilePic!)
          : FittedBox(
              child: Text(
                review.fullname.substring(0, 1).toUpperCase(),
                style: Work4MeTextStyle.h6Medium.copyWith(color: whiteText),
              ),
            ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
