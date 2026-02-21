import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import 'provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _logoScale = Tween<double>(begin: 0.96, end: 1.03).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    ref.read(splashScreenProvider).initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _floatY(double phase) =>
      math.sin((_controller.value * 2 * math.pi) + phase) * 10;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteText,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        epicBlue.withValues(alpha: 0.14),
                        whiteText,
                        whiteText,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -42.w,
                top: 86.h + _floatY(0.5),
                child: _FloatingGraphic(
                  size: 114,
                  color: tileColor.withValues(alpha: 0.65),
                  assetPath: ImageAssetNames.customerLeft,
                ),
              ),
              Positioned(
                right: -38.w,
                top: 136.h + _floatY(2.4),
                child: _FloatingGraphic(
                  size: 108,
                  color: epicBlueSecondary.withValues(alpha: 0.8),
                  assetPath: ImageAssetNames.vendorRight,
                ),
              ),
              Positioned(
                left: 24.w,
                bottom: 180.h + _floatY(1.2),
                child: _FloatingGraphic(
                  size: 70,
                  color: serviceColor5,
                  assetPath: ImageAssetNames.location,
                ),
              ),
              Positioned(
                right: 30.w,
                bottom: 210.h + _floatY(3.2),
                child: _FloatingGraphic(
                  size: 74,
                  color: serviceColor3,
                  assetPath: ImageAssetNames.chatQuestion,
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      Transform.scale(
                        scale: _logoScale.value,
                        child: Container(
                          width: 126.w,
                          height: 126.w,
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: whiteText,
                            borderRadius: BorderRadius.circular(36.r),
                            boxShadow: [
                              BoxShadow(
                                color: epicBlue.withValues(alpha: 0.18),
                                blurRadius: 30,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Image.asset(ImageAssetNames.appLogo),
                        ),
                      ),
                      22.verticalSpace,
                      Text(
                        'NaborGo',
                        style: Work4MeTextStyle.h6SemiBold.copyWith(
                          color: black1,
                          letterSpacing: 0.2,
                        ),
                      ),
                      10.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: Text(
                          'Connecting you with trusted nearby service professionals.',
                          textAlign: TextAlign.center,
                          style: Work4MeTextStyle.body3Regular.copyWith(
                            color: body2Regular,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      SizedBox(
                        width: 26.w,
                        height: 26.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: epicBlue,
                          backgroundColor: epicBlueSecondary,
                        ),
                      ),
                      12.verticalSpace,
                      Text(
                        'Preparing your neighborhood marketplace...',
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: caption1Regular,
                        ),
                      ),
                      40.verticalSpace,
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FloatingGraphic extends StatelessWidget {
  const _FloatingGraphic({
    required this.size,
    required this.color,
    required this.assetPath,
  });

  final double size;
  final Color color;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      padding: EdgeInsets.all((size * 0.16).w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
