import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/models/service_dummy.dart';

class HomeServiceCard extends StatelessWidget {
  const HomeServiceCard({
    super.key,
    required this.service,
    required this.onPressed,
  });

  final Service service;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100.0.h,
      child: MaterialButton(
        elevation: 0,
        onPressed: onPressed,
        padding: EdgeInsets.all(12.0.sp),
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0.r),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 100.w,
              height: 100.h,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0).r,
                image: DecorationImage(
                  image: AssetImage(service.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: 12.0.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          service.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Work4MeTextStyle.body2SemiBold
                              .copyWith(height: 1.2),
                        ),
                      ),
                      SizedBox(width: 4.0.w),
                      IconButton(
                        onPressed: () {},
                        style: IconButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: EdgeInsets.all(8.0.sp),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: SvgPicture.asset(Work4MeSvgAssets.heart),
                      ),
                    ],
                  ),
                  Divider(
                    height: 0,
                    color: dividerColor,
                  ),
                  Row(
                    children: <Widget>[
                      Text(
                        Work4MeText.startsFrom,
                        style: Work4MeTextStyle.caption2Regular,
                      ),
                      SizedBox(width: 4.0.w),
                      Text(
                        service.price.toPrice(),
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: epicBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ],
                  ),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 18.0.sp,
                      ),
                      SizedBox(width: 6.0.w),
                      Text(
                        '${service.averageRating} '
                        '(${service.reviewCount.delimitate()} '
                        'review${service.reviewCount > 1 ? 's' : ''})',
                        style: Work4MeTextStyle.body2SemiBold.copyWith(
                          fontSize: 13.sp,
                        ),
                      )
                    ],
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
