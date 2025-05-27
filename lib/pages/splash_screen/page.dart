import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import 'provider.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(splashScreenProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      // backgroundColor: epicBlue,
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              Work4MeAssetsPath.launcherIcon,
              height: 92.h,
              width: 102.w,
            ),
            SizedBox(height: 1.h),
            Text(
              Work4MeText.work4Me,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w500,
                color: whiteText,
                fontFamily: Work4MeAssetsPath.work4MeFont,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
