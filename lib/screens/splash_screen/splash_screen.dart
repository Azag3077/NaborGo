import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:work4me_mobile/constants/asset_path.dart';
import 'package:work4me_mobile/constants/color_constants.dart';
import 'package:work4me_mobile/constants/text_constants.dart';
import 'package:work4me_mobile/screens/onboarding/onboarding.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const OnboardingScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(color: epicBlue),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              Work4MeAssetsPath.logo,
              height: 92.h,
              width: 102.w,
            ),
            SizedBox(
              height: 1.h,
            ),
            Text(Work4MeText.work4Me,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w500,
                  color: whiteText,
                  fontFamily: Work4MeAssetsPath.work4MeFont,
                ),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
