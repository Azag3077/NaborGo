import 'package:flutter/material.dart';

import '../core/extensions/string.dart';
import '../screens/bank_account_details/bank_account_details_screen.dart';
import '../screens/change_password/change_password_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/complete_order/screen.dart';
import '../screens/document_upload/document_upload_screen.dart';
import '../screens/edit_profile/edit_profile_screen.dart';
import '../screens/login_screen/screen.dart';
import '../screens/media_display/page.dart';
import '../screens/my_services/my_services_screen.dart';
import '../screens/navigation_bar_screen/screen.dart';
import '../screens/onboarding/screen.dart';
import '../screens/orders_screen/bank_transfer.dart';
import '../screens/orders_screen/make_payment.dart';
import '../screens/orders_screen/order_details_page.dart';
import '../screens/orders_screen/payment_options.dart';
import '../screens/otp_verification_screen/screen.dart';
import '../screens/registration/screen.dart';
import '../screens/reset_password/screen.dart';
import '../screens/search_screen/search_screen.dart';
import '../screens/select-auth-method/select_auth_method_screen.dart';
import '../screens/select_login_type_screen/screen.dart';
import '../screens/select_user_type_screen/screen.dart';
import '../screens/splash_screen/screen.dart';
import '../screens/successful_screen/screen.dart';
import '../screens/vendor_list_screen/vendor_list_screen.dart';
import '../screens/vendor_profile/vendor_profile_page.dart';
import '../screens/verification_screen/screen.dart';
import '../screens/wallet_screen/wallet_transaction_history.dart';
import '../screens/wallet_screen/wallet_transaction_history_filter.dart';

export 'router.dart';

Map<String, WidgetBuilder> appRoutes = <String, WidgetBuilder>{
  '/': (context) => const SplashScreen(),
  OnboardingScreen.routeName: (context) => const OnboardingScreen(),
  SelectLoginTypeScreen.routeName: (context) => const SelectLoginTypeScreen(),
  LoginScreen.routeName: (context) => const LoginScreen(),
  RegistrationScreen.routeName: (context) => const RegistrationScreen(),
  ResetPasswordScreen.routeName: (context) => const ResetPasswordScreen(),
  AppRoutes.verification.routeName: (context) => const VerificationScreen(),
  AppRoutes.otpVerification.routeName: (context) =>
      const OtpVerificationScreen(),
  SelectUserTypeScreen.routeName: (context) => const SelectUserTypeScreen(),
  AppRoutes.successful.routeName: (context) => const SuccessfulScreen(),
  AppRoutes.navigation.routeName: (context) => const NavigationScreen(),
  AppRoutes.walletTransactionHistory.routeName: (context) =>
      const WalletTransactionHistoryScreen(),
  AppRoutes.makePayment.routeName: (context) => const MakePaymentScreen(),
  AppRoutes.vendorProfile.routeName: (context) => const VendorProfileScreen(),
  // AppRoutes.cancelledOrders.routeName: (context) => const CancelledOrdersWidget(),
  AppRoutes.paymentOptions.routeName: (context) => const PaymentOptionsScreen(),
  AppRoutes.chat.routeName: (context) => const ChatScreen(),
  AppRoutes.changePassword.routeName: (context) => const ChangePasswordScreen(),
  AppRoutes.bankTransfer.routeName: (context) => const BankTransferScreen(),
  AppRoutes.walletTransactionHistoryFilter.routeName: (context) =>
      const WalletTransactionHistoryFilterScreen(),
  AppRoutes.mediaDisplay.routeName: (context) => const MediaDisplayPage(),
  AppRoutes.editProfile.routeName: (context) => const EditProfileScreen(),
  AppRoutes.bankAccountDetails.routeName: (context) =>
      const BankAccountDetailsScreen(),
  AppRoutes.myServices.routeName: (context) => const MyServicesScreen(),
  AppRoutes.documentUpload.routeName: (context) => const DocumentUploadScreen(),
  AppRoutes.orderDetailsPage.routeName: (context) =>
      const OrderDetailsPageScreen(),
  AppRoutes.search.routeName: (context) => const SearchScreen(),
  AppRoutes.vendorList.routeName: (context) => const VendorListScreen(),
  AppRoutes.completeOrder.routeName: (context) => const CompleteOrderScreen(),
  SelectAuthMethodScreen.routeName: (context) => const SelectAuthMethodScreen()
};

enum AppRoutes {
  verification,
  otpVerification,
  successful,
  navigation,
  walletTransactionHistory,
  makePayment,
  // cancelledOrders,
  paymentOptions,
  vendorProfile,
  bankTransfer,
  walletTransactionHistoryFilter,
  orderDetailsPage,
  changePassword,
  chat,
  mediaDisplay,
  editProfile,
  bankAccountDetails,
  myServices,
  documentUpload,
  search,
  vendorList,
  completeOrder,
  ;

  String get routeName => '/${name.lowerCamelCaseToLowerSnakeCase}';
}
