import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/text_style_constants.dart';
import '../../../routers/app_routes.dart';

class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.assetPath,
    required this.color,
    required this.text,
  });

  final String assetPath;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () => pushNamed(context, AppRoutes.vendorList.routeName,
              arguments: text),
          child: Column(
            children: <Widget>[
              Container(
                height: constraints.maxWidth,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8.0.r),
                ),
                child: SvgPicture.asset(assetPath),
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
