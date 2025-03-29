import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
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
    return SizedBox(
      height: 100.0.h,
      child: MaterialButton(
        elevation: 0,
        color: const Color(0xFFF1F0F1),
        onPressed: onPressed,
        padding: EdgeInsets.all(12.0.sp),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0.r),
        ),
        child: Row(
          children: <Widget>[
            ImageLoader(
              vendorService.photoUri,
              width: 100.w,
              height: 100.w,
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0),
                color: Colors.grey.shade200,
              ),
            ),
            SizedBox(width: 12.0.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    vendorService.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Work4MeTextStyle.body2SemiBold.copyWith(height: 1.2),
                  ),
                  if (vendorService.completedJobCount > 0) ...[
                    16.verticalSpace,
                    Text(
                      '${vendorService.completedJobCount} '
                      'Job${vendorService.completedJobCount > 1 ? 's' : ''} '
                      'completed.',
                      style: Work4MeTextStyle.caption2Regular,
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                if (vendorService.minutesToArrive != null)
                  Text(
                    vendorService.minutesToArrive!.toFormattedString(),
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: epicBlue,
                    ),
                  ),
                16.verticalSpace,
                if (vendorService.rating != null)
                  Row(
                    children: <Widget>[
                      Icon(
                        CupertinoIcons.star_fill,
                        color: Colors.amber.shade400,
                        size: 18.0.sp,
                      ),
                      SizedBox(width: 6.0.w),
                      Text(
                        vendorService.rating.toString(),
                        style: Work4MeTextStyle.body2SemiBold.copyWith(
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
