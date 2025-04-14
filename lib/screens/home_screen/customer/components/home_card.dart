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
                child: FittedBox(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: Work4MeTextStyle.body2Medium.copyWith(
                      height: 1,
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
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.all(16.0.sp),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16.0.w,
        mainAxisSpacing: 8.0.h,
        childAspectRatio: 0.7,
      ),
      children: List.generate(length, (_) => const QuickRequestLoadingCard()),
    );
  }
}

class ServiceLoadingListView extends StatelessWidget {
  const ServiceLoadingListView({super.key, this.lenght = 3});

  final int lenght;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      itemCount: lenght,
      padding: EdgeInsets.all(16.0.sp),
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => SizedBox(height: 16.0.h),
      itemBuilder: (_, __) {
        return Container(
          height: 104.0.h,
          padding: EdgeInsets.symmetric(
            horizontal: 12.0.w,
            vertical: 12.0.h,
          ),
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
                              DataLoader(
                                height: 12.0.h,
                              ),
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
