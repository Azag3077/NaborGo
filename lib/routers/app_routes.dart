import 'package:flutter/material.dart';

import '../core/extensions/string.dart';
import '../screens/customer_registration_screen/screen.dart';
import '../screens/login_screen/screen.dart';
import '../screens/navigation_bar_screen/screen.dart';
import '../screens/onboarding/screen.dart';
import '../screens/otp_verification_screen/screen.dart';
import '../screens/select_user_type_screen/screen.dart';
import '../screens/splash_screen/screen.dart';
import '../screens/successful_screen/screen.dart';
import '../screens/vendor_registration_screen/screen.dart';
import '../screens/verification_screen/screen.dart';

export 'router.dart';

Map<String, WidgetBuilder> appRoutes = <String, WidgetBuilder>{
  '/': (context) => const SplashScreen(),
  AppRoutes.onboarding.routeName: (context) => const OnboardingScreen(),
  AppRoutes.login.routeName: (context) => LoginScreen(),
  AppRoutes.customerReg.routeName: (context) => CustomerRegistrationScreen(),
  AppRoutes.vendorReg.routeName: (context) => VendorRegistrationScreen(),
  AppRoutes.verification.routeName: (context) => const VerificationScreen(),
  AppRoutes.otpVerification.routeName: (context) =>
      const OtpVerificationScreen(),
  AppRoutes.selectUserType.routeName: (context) => const SelectUserTypeScreen(),
  AppRoutes.successful.routeName: (context) => const SuccessfulScreen(),
  AppRoutes.navigation.routeName: (context) => const NavigationScreen(),
};

enum AppRoutes {
  splash,
  onboarding,
  customerReg,
  vendorReg,
  verification,
  otpVerification,
  selectUserType,
  successful,
  navigation,
  login;

  String get routeName => '/${name.lowerCamelCaseToLowerSnakeCase}';
}
