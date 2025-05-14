import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';

class AnimatedAlertBanner extends StatefulWidget {
  const AnimatedAlertBanner({
    super.key,
    required this.shouldShowBanner,
    required this.callback,
    this.serviceName,
  });

  final bool shouldShowBanner;
  final VoidCallback callback;
  final String? serviceName;

  @override
  State<AnimatedAlertBanner> createState() => _AnimatedAlertBannerState();
}

class _AnimatedAlertBannerState extends State<AnimatedAlertBanner> {
  final _shouldShowBannerValueNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    if (widget.shouldShowBanner) _initialize();
  }

  Future<void> _initialize() async {
    await Future.delayed(1.seconds);
    if (!mounted) return;
    _shouldShowBannerValueNotifier.value = true;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _shouldShowBannerValueNotifier,
      builder: (_, shouldShowBanner, __) {
        return CustomAnimatedSwitcher(
          value: shouldShowBanner,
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
                        text: widget.serviceName,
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
                    onPressed: widget.callback,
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
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.8, 0.8), duration: 400.ms)
              .moveY(begin: 50, duration: 400.ms),
        );
      },
    );
  }
}
