import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/image.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/duration.dart';
import '../../../data/models/vendor_service.dart';

class VendorServiceCard extends StatelessWidget {
  const VendorServiceCard({
    super.key,
    required this.vendorService,
    required this.onPressed,
  });

  final VendorService vendorService;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final int jobs = vendorService.completedJobCount;
    final double? rating = vendorService.rating;
    final int reviewCount = vendorService.totalReviewCount;
    final String? etaText = vendorService.minutesToArrive?.toFormattedString();

    return MaterialButton(
      elevation: 0,
      color: const Color(0xFFF1F0F1),
      onPressed: onPressed,
      padding: EdgeInsets.all(10.0.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vendor image
          ImageLoader1(
            vendorService.photoUri,
            dimension: 80.0.w,
            radius: 12.0.r,
            fit: BoxFit.cover,
          ),
          SizedBox(width: 12.0.w),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + ETA in one row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        vendorService.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Work4MeTextStyle.body2SemiBold,
                      ),
                    ),
                    if (etaText != null && etaText.isNotEmpty) ...[
                      SizedBox(width: 8.0.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h
                        ),
                        decoration: BoxDecoration(
                          color: epicBlueSecondary,
                          borderRadius: BorderRadius.circular(999.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(CupertinoIcons.time,
                                size: 12.sp, color: epicBlue),
                            SizedBox(width: 4.w),
                            Text(
                              etaText,
                              style: Work4MeTextStyle.caption1Regular.copyWith(
                                color: epicBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      SizedBox(width: 8.0.w),
                      Text(
                        'Recently active',
                        style: Work4MeTextStyle.caption1Regular.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),

                SizedBox(height: 8.h),

                // Jobs + Rating row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        jobs > 0
                            ? '$jobs ${jobs == 1 ? 'job' : 'jobs'} completed'
                            : 'New on NaborGo',
                        style: Work4MeTextStyle.caption2Regular,
                      ),
                    ),
                    if (rating != null) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: .15),
                          borderRadius: BorderRadius.circular(999.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(CupertinoIcons.star_fill,
                                color: Colors.amber.shade400, size: 14.sp),
                            SizedBox(width: 4.w),
                            Text(
                              reviewCount > 0
                                  ? '${rating.toStringAsFixed(1)} ($reviewCount)'
                                  : rating.toStringAsFixed(1),
                              style: Work4MeTextStyle.caption1Regular.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (reviewCount > 0) ...[
                      Text(
                        '($reviewCount reviews)',
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ] else ...[
                      Text(
                        'No reviews yet',
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
