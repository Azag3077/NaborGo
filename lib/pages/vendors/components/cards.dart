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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16.0.r),
        child: Container(
          padding: EdgeInsets.all(14.0.w),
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
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vendor image with gradient border
              Container(
                padding: EdgeInsets.all(2.5.r),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.0.r),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  padding: EdgeInsets.all(2.r),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.0.r),
                    child: ImageLoader1(
                      vendorService.photoUri,
                      dimension: 80.0.w,
                      radius: 0,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 14.0.w),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      vendorService.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Work4MeTextStyle.body2SemiBold.copyWith(
                        fontSize: 15.sp,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 6.h),

                    // Jobs completed / New badge
                    Row(
                      children: [
                        Icon(
                          jobs > 0 ? Icons.verified_rounded : Icons.new_releases_rounded,
                          size: 14.sp,
                          color: jobs > 0 ? epicBlue : Colors.orange.shade600,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          jobs > 0
                              ? '$jobs ${jobs == 1 ? 'job' : 'jobs'} completed'
                              : 'New on NaborGo',
                          style: Work4MeTextStyle.caption1Regular.copyWith(
                            color: jobs > 0 ? Colors.grey.shade700 : Colors.orange.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    // Rating + ETA row
                    Row(
                      children: [
                        if (rating != null) ...[
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFFFFF8E1),
                                  const Color(0xFFFFFBF0),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFA940).withOpacity(0.15),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: const Color(0xFFFFA940),
                                  size: 14.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  reviewCount > 0
                                      ? '${rating.toStringAsFixed(1)} ($reviewCount)'
                                      : rating.toStringAsFixed(1),
                                  style: Work4MeTextStyle.caption1Regular.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFFA940),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                        ],
                        if (etaText != null && etaText.isNotEmpty) ...[
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: epicBlue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13.sp,
                                  color: epicBlue,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  etaText,
                                  style: Work4MeTextStyle.caption1Regular.copyWith(
                                    color: epicBlue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
        ),
      ),
    );
  }
}
