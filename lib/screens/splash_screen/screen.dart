import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/dio_client.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../login_screen/screen.dart';
import '../onboarding/screen.dart';
import '../select_login_type_screen/screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  late final DateTime _startTime;

  @override
  void initState() {
    _startTime = DateTime.now();
    _getNextScreen();
    super.initState();
  }

  Future<void> _getNextScreen() async {
    late final String routeName;

    if (DioClient.tokens != null) {
      final user = await UserProfile.fromStorage;
      ref.read(userProfileProvider.notifier).state = user!;
      routeName = AppRoutes.navigation.routeName;
    } else if (await AuthApiService().isOnBoarded) {
      routeName = LoginScreen.routeName;
    } else {
      routeName = OnboardingScreen.routeName;
    }

    _gotoOnboardingPage(routeName);
  }

  Future<void> _gotoOnboardingPage(String routeName) async {
    final timeSpent = DateTime.now().difference(_startTime).inMilliseconds;
    final splashDelay = Duration(seconds: 2).inMilliseconds;

    final delay = max(0, splashDelay - timeSpent);

    await Future.delayed(Duration(milliseconds: delay));

    if (!mounted) return;

    pushReplacementNamed(context, routeName);
  }

  Future<void> _loginWithTokens() async {
    final response = await AuthApiService.loginWithTokens();

    if (!mounted) return;

    if (response.hasError) {
      return pushReplacementNamed(context, OnboardingScreen.routeName);
    }

    if (response.hasData) {
      pushReplacementNamed(context, SelectLoginTypeScreen.routeName);
      ref.read(userProfileProvider.notifier).state = response.data!;
    }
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
