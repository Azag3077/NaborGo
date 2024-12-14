import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../components/place_holders.dart';
import '../../../../constants/text_style_constants.dart';

class QuickRequestCard extends StatelessWidget {
  const QuickRequestCard({
    super.key,
    this.id,
    required this.iconUrl,
    required this.color,
    required this.text,
    required this.onPressed,
  });

  final int? id;
  final String iconUrl;
  final Color color;
  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: onPressed,
          child: Column(
            children: <Widget>[
              Container(
                height: constraints.maxWidth,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8.0.r),
                ),
                child: id == null
                    ? SvgPicture.asset(iconUrl)
                    : CachedSvgImage(iconUrl, width: 24.0.w, baseColor: color),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: Work4MeTextStyle.body2Medium.copyWith(
                      height: 1.2,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
