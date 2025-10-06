import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../constants/text_style_constants.dart';
import '../../../constants/color_constants.dart';

class EarnByHelpingBanner extends StatelessWidget {
  const EarnByHelpingBanner({
    super.key,
    required this.onExplore,
  });

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        12.0.verticalSpace,
        const _Divider(),
        Container(
          margin: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 8.0.h
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 8.0.h,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F1FF),
            borderRadius: BorderRadius.circular(12.0.r),
          ),
          child: Row(
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(8.0.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.0.r)
                ),
                child: Icon(
                  Icons.volunteer_activism,
                  color: epicBlue,
                ),
              ),
              12.horizontalSpace,

              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Earn by helping',
                      style: Work4MeTextStyle.body2SemiBold
                    ),
                    2.verticalSpace,
                    Text(
                      'Answer community requests',
                      style: Work4MeTextStyle.caption2Regular
                    ),
                  ],
                ),
              ),

              8.horizontalSpace,
              // CTA Button
              InkWell(
                onTap: onExplore,
                borderRadius: BorderRadius.circular(8.0.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.0.w,
                    vertical: 6.0.h,
                  ),
                  decoration: BoxDecoration(
                    color: epicBlue,
                    borderRadius: BorderRadius.circular(8.0.r),
                  ),
                  child: Text(
                    'Explore>',
                    style: Work4MeTextStyle.caption2Regular.copyWith(
                      fontWeight: FontWeight.w600,
                      //color: Colors.blue.shade700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const _Divider(),
        3.0.verticalSpace,
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      thickness: 1.2.h,
      height: 1.0,
      endIndent: 16.w,
      indent: 16.w,
      color: const Color(0xFFE0E0E0),
    );
  }
}
