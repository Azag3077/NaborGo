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

  Color sharpenColor({
    double saturationBoost = 0.7,
    double lightnessDrop = 0.5,
    //double saturationBoost = 0.5,
    //double lightnessDrop = 0.3,
  }) {
    // Convert to HSL
    final hsl = HSLColor.fromColor(color);

    // Increase saturation and adjust lightness
    final saturation = (hsl.saturation + saturationBoost).clamp(0.0, 1.0);
    final lightness = (hsl.lightness - lightnessDrop).clamp(0.0, 1.0);
    final sharper = hsl.withSaturation(saturation).withLightness(lightness);

    return sharper.toColor();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Tooltip(
          message: text,
          child: GestureDetector(
            onTap: onPressed,
            child: Column(
              children: <Widget>[
                Container(
                  width: constraints.maxWidth,
                  height: constraints.maxWidth,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E5EA),
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  child: SizedBox(
                    width: 32.0.w,
                    height: 32.0.w,
                    child: id == null
                        ? SvgPicture.asset(
                            iconUrl,
                            fit: BoxFit.contain,
                          )
                        : CachedSvgImage(
                            iconUrl,
                            width: 32.0.w,
                            height: 32.0.w,
                            baseColor: color,
                            iconColor: sharpenColor(),
                          ),
                  ),
                ),
                SizedBox(height: 8.0.h),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Text(
                      text,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Work4MeTextStyle.body2Medium.copyWith(
                        height: 1.15,
                        color: Colors.grey.shade800,
                        fontSize: 12.spMin,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class QuickRequestLoadingCard extends StatelessWidget {
  const QuickRequestLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Expanded(child: DataLoader()),
        DataLoader(
          height: 8.0.h,
          margin: EdgeInsets.all(8.0.sp),
        ),
      ],
    );
  }
}

class QuickRequestLoadingGrid extends StatelessWidget {
  const QuickRequestLoadingGrid({
    super.key,
    this.length = 8,
  });

  final int length;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth < 360 ? 3 : 4;
    final spacing = screenWidth < 360 ? 24.0.w : 32.0.w;
    
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.all(16.0.sp),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: 8.0.h,
        childAspectRatio: 0.65,
      ),
      children: List.generate(length, (_) => const QuickRequestLoadingCard()),
    );
  }
}

class ServiceLoadingListView extends StatelessWidget {
  const ServiceLoadingListView({
    super.key,
    this.length = 5,
    this.padding,
  });

  final int length;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: length,
      padding: padding ?? EdgeInsets.all(16.0.sp),
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, __) {
        return Container(
          height: 104.0.h,
          padding: EdgeInsets.symmetric(vertical: 12.0.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0.r),
            color: Colors.grey.shade50,
          ),
          child: Row(
            children: <Widget>[
              DataLoader(
                height: 80.0.h,
                width: 80.0.h,
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            children: <Widget>[
                              DataLoader(height: 12.0.h),
                              SizedBox(height: 8.0.h),
                              DataLoader(
                                height: 8.0.h,
                                margin: EdgeInsets.only(right: 50.0.w),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 16.0.w),
                        DataLoader(
                          width: 32.0.h,
                          height: 32.0.h,
                          radius: 16.0.h,
                        )
                      ],
                    ),
                    const Spacer(),
                    DataLoader(
                      height: 24.0.h,
                      radius: 4.0.r,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
