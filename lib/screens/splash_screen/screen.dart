import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    Future.delayed(const Duration(seconds: 5), _getNextScreen);
    super.initState();
  }

  Future<void> _getNextScreen() async{
    final apiService = await ref.read(apiServiceProvider.future);
    final isOnBoarded = await apiService.auth.isOnBoarded;
    _gotoNextScreen(isOnBoarded ? AppRoutes.onboarding.routeName : AppRoutes.onboarding.routeName);
  }

  // : AppRoutes.login.routeName);

  // final userProfile = await UserProfile.fromStorage;
  // print(await ApiServices.auth.accessTokenIsStillValid);
  // if (userProfile == null) {
  //   _gotoNextScreen(AppRoutes.onboarding.routeName);
  // } else {
  //   ref.read(userProfileProvider.notifier).state = userProfile;
  //   _gotoNextScreen(AppRoutes.navigation.routeName);
  // }

  void _gotoNextScreen(String routeName) =>
      pushReplacementNamed(context, routeName);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      backgroundColor: epicBlue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              Work4MeAssetsPath.logo,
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
