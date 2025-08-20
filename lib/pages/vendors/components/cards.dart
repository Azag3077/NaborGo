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
      padding: EdgeInsets.all(8.0.sp),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Vendor image
          ImageLoader1(
            vendorService.photoUri,
            dimension: 80.0.w,
            radius: 8.0.r,
            fit: BoxFit.cover,
          ),
          SizedBox(width: 12.0.w),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Top row: name + ETA
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        vendorService.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Work4MeTextStyle.body2SemiBold
                      ),
                    ),
                    if (etaText != null)
                      Container(
                        margin: EdgeInsets.only(left: 8.0.w),
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.0.w, vertical: 4.0.h),
                        decoration: BoxDecoration(
                          color: epicBlueSecondary,
                          borderRadius: BorderRadius.circular(999.r),
                        ),
                        child: Text(
                          etaText,
                          style: Work4MeTextStyle.caption1Regular.copyWith(
                            color: epicBlue,
                          ),
                        ),
                      )
                    else
                      Text(
                        'Recently active',
                        style: Work4MeTextStyle.caption1Regular.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),

                12.verticalSpace,

                // Bottom row: jobs/new + rating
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
                    if (rating != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.0.w, vertical: 4.0.h),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: .15),
                          borderRadius: BorderRadius.circular(999.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              CupertinoIcons.star_fill,
                              color: Colors.amber.shade400,
                              size: 16.0.sp,
                            ),
                            SizedBox(width: 4.0.w),
                            Text(
                              reviewCount > 0
                                  ? '${rating.toStringAsFixed(1)} ($reviewCount)'
                                  : rating.toStringAsFixed(1),
                              style: Work4MeTextStyle.body2SemiBold.copyWith(
                                fontSize: 13.spMin,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (reviewCount <= 0)
                      Text(
                        'No reviews yet',
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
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