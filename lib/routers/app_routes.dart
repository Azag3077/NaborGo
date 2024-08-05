import 'package:flutter/material.dart';

import '../core/extensions/string.dart';
import '../screens/bookings_screen/bank_transfer.dart';
import '../screens/bookings_screen/make_payment.dart';
import '../screens/bookings_screen/payment_options.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/customer_registration_screen/screen.dart';
import '../screens/image_viewer/page.dart';
import '../screens/login_screen/screen.dart';
import '../screens/navigation_bar_screen/screen.dart';
import '../screens/onboarding/screen.dart';
import '../screens/otp_verification_screen/screen.dart';
import '../screens/change_password/change_password_screen.dart';
import '../screens/select_user_type_screen/screen.dart';
import '../screens/splash_screen/screen.dart';
import '../screens/successful_screen/screen.dart';
import '../screens/vendor_profile/vendor_profile_page.dart';
import '../screens/vendor_registration_screen/screen.dart';
import '../screens/verification_screen/screen.dart';
import '../screens/wallet_screen/wallet_transaction_history.dart';
import '../screens/wallet_screen/wallet_transaction_history_filter.dart';

export 'router.dart';

Map<String, WidgetBuilder> appRoutes = <String, WidgetBuilder>{
  '/': (context) => const SplashScreen(),
  AppRoutes.onboarding.routeName: (context) => const OnboardingScreen(),
  AppRoutes.login.routeName: (context) => const LoginScreen(),
  AppRoutes.customerReg.routeName: (context) => CustomerRegistrationScreen(),
  AppRoutes.vendorReg.routeName: (context) => const VendorRegistrationScreen(),
  AppRoutes.verification.routeName: (context) => const VerificationScreen(),
  AppRoutes.otpVerification.routeName: (context) =>
      const OtpVerificationScreen(),
  AppRoutes.selectUserType.routeName: (context) => const SelectUserTypeScreen(),
  AppRoutes.successful.routeName: (context) => const SuccessfulScreen(),
  AppRoutes.navigation.routeName: (context) => const NavigationScreen(),
  AppRoutes.walletTransactionHistory.routeName: (context) =>
      const WalletTransactionHistoryScreen(),
  AppRoutes.makePayment.routeName: (context) => const MakePaymentScreen(),
  AppRoutes.vendorProfile.routeName: (context) => const VendorProfilePage(),
  // AppRoutes.cancelledBookings.routeName: (context) => const CancelledBookingsWidget(),
  AppRoutes.paymentOptions.routeName: (context) => const PaymentOptionsScreen(),
  AppRoutes.chat.routeName: (context) => const ChatScreen(),
  AppRoutes.changePassword.routeName: (context) => const ChangePasswordScreen(),
  AppRoutes.bankTransfer.routeName: (context) => const BankTransferScreen(),
  AppRoutes.walletTransactionHistoryFilter.routeName: (context) =>
      const WalletTransactionHistoryFilterScreen(),
  AppRoutes.imageViewer.routeName: (context) => const ImageViewerPage(),
};

enum AppRoutes {
  splash,
  onboarding,
  login,
  customerReg,
  vendorReg,
  verification,
  otpVerification,
  selectUserType,
  successful,
  navigation,
  walletTransactionHistory,
  makePayment,
  // cancelledBookings,
  paymentOptions,
  vendorProfile,
  bankTransfer,
  walletTransactionHistoryFilter,
  changePassword,
  chat,
  imageViewer;

  String get routeName => '/${name.lowerCamelCaseToLowerSnakeCase}';
}
