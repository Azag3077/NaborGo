import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../task_order_details/regular/components/banner.dart';

class AnimatedAlertBanner1 extends ConsumerWidget {
  const AnimatedAlertBanner1({
    super.key,
    required this.callback,
    this.serviceName,
    this.onComplete,
    this.target,
  });

  final VoidCallback callback;
  final String? serviceName;
  final VoidCallback? onComplete;
  final double? target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnimatedAlertBanner(
      target: target,
      onComplete: onComplete,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.0.w),
        margin: EdgeInsets.only(bottom: 16.0.h),
        decoration: BoxDecoration(
          color: Colors.amber.shade100,
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            12.0.verticalSpace,
            Text.rich(
              style: TextStyle(fontSize: 14.0.sp),
              TextSpan(
                children: <InlineSpan>[
                  WidgetSpan(
                    child: Icon(
                      Icons.warning,
                      size: 18.0.sp,
                      color: Colors.amber.shade900,
                    ),
                  ),
                  const TextSpan(text: 'You have a pending '),
                  TextSpan(
                    text: serviceName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const TextSpan(text: ' request.'),
                ],
              ),
            ),
            4.0.verticalSpace,
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: callback,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.zero,
                  backgroundColor: epicBlue,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.0.w,
                    vertical: 6.0.w,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      6.0.r,
                    ),
                  ),
                  textStyle: TextStyle(fontSize: 14.0.sp),
                ),
                child: const Text('View current request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
