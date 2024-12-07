import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/models/vendor_service.dart';

class VendorServiceCard extends StatelessWidget {
  const VendorServiceCard({
    super.key,
    required this.vendorService,
    required this.onPressed,
  });

  final VendorService vendorService;
  final VoidCallback onPressed;

  bool _showHalfFillStar(int index) =>
      vendorService.rating! > index &&
      vendorService.rating! - vendorService.rating!.floor() > .4;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100.0.h,
      child: MaterialButton(
        elevation: 1,
        color: cardColor,
        onPressed: onPressed,
        padding: EdgeInsets.all(12.0.sp),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0.r),
        ),
        child: Row(
          children: <Widget>[
            ImageLoader(
              vendorService.photoUri,
              width: 100.w,
              height: 100.h,
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade200,
              ),
            ),
            SizedBox(width: 12.0.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    vendorService.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Work4MeTextStyle.body2SemiBold.copyWith(height: 1.2),
                  ),
                  if (vendorService.minutesToArrive != null)
                    Text(
                      '${vendorService.minutesToArrive} '
                      'min${vendorService.minutesToArrive! > 1 ? 's' : ''} '
                      'away from you.',
                      style: Work4MeTextStyle.caption2Regular,
                    ),
                  if (vendorService.completedJobCount > 0)
                    Text(
                      '${vendorService.completedJobCount} '
                      'Job${vendorService.completedJobCount > 1 ? 's' : ''} '
                      'completed.',
                      style: Work4MeTextStyle.caption2Regular,
                    )
                  else
                    Divider(color: dividerColor),
                  const Spacer(),
                  if (vendorService.rating != null)
                    Row(
                      children: <Widget>[
                        for (var index = 0; index < 5; index++)
                          Icon(
                            vendorService.rating!.floor() > index
                                ? CupertinoIcons.star_fill
                                : _showHalfFillStar(index)
                                    ? CupertinoIcons.star_lefthalf_fill
                                    : CupertinoIcons.star,
                            color: Colors.amber.shade400,
                            size: 18.0.sp,
                          ),
                        SizedBox(width: 6.0.w),
                        Text(
                          '${vendorService.rating} '
                          '(${vendorService.totalReviewCount})',
                          style: Work4MeTextStyle.body2SemiBold.copyWith(
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      'No reviews yet',
                      style: Work4MeTextStyle.caption2Regular,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
