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
    final bool isExperienced = jobs > 20;
    final bool isVeryStale = vendorService.isLocationVeryStale;
    final String? locationAge = vendorService.locationAgeText;
    final Duration? mta = vendorService.minutesToArrive;
    final String? etaText = mta == null
        ? null
        : isVeryStale
            ? null
            : locationAge != null
                ? mta.toFormattedString()
                : mta.toFormattedString();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18.0.r),
        child: Container(
          padding: EdgeInsets.all(16.0.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                epicBlue.withOpacity(0.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18.0.r),
            border: Border.all(
              color: epicBlue.withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: epicBlue.withOpacity(0.08),
                blurRadius: 16,
                spreadRadius: 1,
                offset: const Offset(0, 4),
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
                  padding: EdgeInsets.all(2.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.0.r),
                    child: ImageLoader1(
                      vendorService.photoUri,
                      dimension: 88.0.w,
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
                    // Name with badge for experienced vendors
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            vendorService.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Work4MeTextStyle.body2SemiBold.copyWith(
                              fontSize: 16.sp,
                              height: 1.3,
                              color: Colors.black87,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        if (isExperienced)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  epicBlue.withOpacity(0.15),
                                  epicBlue.withOpacity(0.25),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 12.sp,
                                  color: epicBlue,
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  'PRO',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w800,
                                    color: epicBlue,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    // Jobs completed with better styling
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4.r),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 14.sp,
                            color: jobs > 0 ? const Color(0xFF34A852) : Colors.grey.shade500,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          jobs > 0
                              ? '$jobs ${jobs == 1 ? 'job' : 'jobs'} completed'
                              : 'New on NaborGo',
                          style: Work4MeTextStyle.caption1Regular.copyWith(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                            fontSize: 12.5.sp,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),

                    // Rating + ETA row
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 6.h,
                      children: [
                        if (rating != null)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFF8E1), Color(0xFFFFFBF0)],
                              ),
                              borderRadius: BorderRadius.circular(10.r),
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
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: const Color(0xFFFFA940),
                                  size: 15.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  reviewCount > 0
                                      ? '${rating.toStringAsFixed(1)} ($reviewCount)'
                                      : rating.toStringAsFixed(1),
                                  style: Work4MeTextStyle.caption1Regular.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFFFFA940),
                                    fontSize: 12.5.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (isVeryStale && locationAge != null)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE8F5E9), Color(0xFFF1F8F2)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10.r),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF34A852).withOpacity(0.12),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.near_me_rounded,
                                  size: 14.sp,
                                  color: const Color(0xFF2E7D32),
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'Near you',
                                  style: Work4MeTextStyle.caption1Regular.copyWith(
                                    color: const Color(0xFF2E7D32),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (etaText != null && etaText.isNotEmpty)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  epicBlue.withOpacity(0.12),
                                  epicBlue.withOpacity(0.07),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10.r),
                              boxShadow: [
                                BoxShadow(
                                  color: epicBlue.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 14.sp,
                                      color: epicBlue,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      etaText,
                                      style: Work4MeTextStyle.caption1Regular.copyWith(
                                        color: epicBlue,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                if (locationAge != null) ...[
                                  SizedBox(height: 2.h),
                                  Text(
                                    'updated $locationAge',
                                    style: Work4MeTextStyle.caption1Regular.copyWith(
                                      color: epicBlue.withOpacity(0.6),
                                      fontWeight: FontWeight.w500,
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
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
