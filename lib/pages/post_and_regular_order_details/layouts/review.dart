import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../constants/color_constants.dart';

class ReviewLayout extends StatelessWidget {
  const ReviewLayout({
    super.key,
    required this.onReviewOrder,
  });

  final VoidCallback onReviewOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.0.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0.r),
        color: epicBlueSecondary,
      ),
      child: Column(
        spacing: 4.0.h,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.star_rounded,
                size: 26.0.spMin,
                color: Colors.amber.shade700,
              ),
              Flexible(
                child: Text(
                  'Loved the service? Let others know.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.0.spMin,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          AppButton.outlinedPrimary(
            text: 'Review Order',
            onPressed: onReviewOrder,
          ),
          Text(
            'Your review helps neighbors '
            'find the best helper.',
            style: TextStyle(
              fontSize: 13.0.spMin,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
