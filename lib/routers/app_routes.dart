import 'package:flutter/material.dart';

import '../components/webview.dart';
import '../core/extensions/string.dart';
import '../pages/account/customer/page.dart';
import '../pages/booking_summary/page.dart';
import '../pages/contact_support/page.dart';
import '../pages/dispute/page.dart';
import '../pages/edit_profile/page.dart';
import '../pages/help_feed/page.dart';
import '../pages/issue_report/page.dart';
import '../pages/kyc/page.dart';
import '../pages/login/page.dart';
import '../pages/my_post_response/page.dart';
import '../pages/notification/page.dart';
import '../pages/offer_help/page.dart';
import '../pages/onboarding/page.dart';
import '../pages/password_manager/page.dart';
import '../pages/post_order_details/page.dart';
import '../pages/post_request/page.dart';
import '../pages/profile/page.dart';
import '../pages/rate_vendor/page.dart';
import '../pages/registration/page.dart';
import '../pages/reset_password/page.dart';
import '../pages/select_login_type/page.dart';
import '../pages/select_signup_type/page.dart';
import '../pages/select_user_type/screen.dart';
import '../pages/splash_screen/page.dart';
import '../pages/task_order_details/post/customer/page.dart';
import '../pages/task_order_details/post/customer_order/page.dart';
import '../pages/task_order_details/post/vendor/page.dart';
import '../pages/task_order_details/post/vendor_from_regular/page.dart';
import '../pages/task_order_details/regular/customer/page.dart';
import '../pages/vendor_profile/page.dart';
import '../pages/vendors/page.dart';
import '../pages/verify_otp/page.dart';
import '../screens/bank_account_details/bank_account_details_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/complete_order/screen.dart';
import '../screens/document_upload/document_upload_screen.dart';
import '../screens/media_display/page.dart';
import '../screens/my_services/my_services_screen.dart';
import '../screens/navigation_bar_screen/screen.dart';
import '../screens/orders_screen/bank_transfer.dart';
import '../screens/orders_screen/make_payment.dart';
import '../screens/orders_screen/order_details_page.dart';
import '../screens/orders_screen/payment_options.dart';
import '../screens/otp_verification_screen/screen.dart';
import '../screens/search_screen/search_screen.dart';
import '../screens/successful_screen/screen.dart';
import '../screens/verification_screen/screen.dart';
import '../screens/wallet_screen/wallet_transaction_history.dart';
import '../screens/wallet_screen/wallet_transaction_history_filter.dart';

export 'router.dart';

T _getArgs<T>(BuildContext context) =>
    ModalRoute.of(context)!.settings.arguments as T;

Map<String, WidgetBuilder> appRoutes = <String, WidgetBuilder>{
  '/': (context) => const SplashScreen(),
  OnboardingScreen.routeName: (context) => const OnboardingScreen(),
  SelectUserTypeScreen.routeName: (context) => const SelectUserTypeScreen(),
  SelectLoginTypeScreen.routeName: (context) => const SelectLoginTypeScreen(),
  LoginScreen.routeName: (context) => const LoginScreen(),
  SelectSignupType.routeName: (context) => const SelectSignupType(),
  RegistrationScreen.routeName: (context) => const RegistrationScreen(),
  ResetPasswordScreen.routeName: (context) => const ResetPasswordScreen(),
  KycPage.routeName: (context) => const KycPage(),
  VerifyOtpPage.routeName: (context) => const VerifyOtpPage(),
  NotificationPage.routeName: (context) => const NotificationPage(),
  EditProfileScreen.routeName: (context) => const EditProfileScreen(),
  ProfileScreen.routeName: (context) => const ProfileScreen(),
  PasswordManager.routeName: (context) => const PasswordManager(),
  HelpFeedPage.routeName: (context) => const HelpFeedPage(),
  BookingSummaryPage.routeName: (context) => const BookingSummaryPage(),
  VendorsPage.routeName: (context) => const VendorsPage(),
  VendorProfilePage.routeName: (context) => const VendorProfilePage(),
  RateVendorPage.routeName: (context) => RateVendorPage(),
  OfferHelpPage.routeName: (context) => const OfferHelpPage(),
  PostOrderDetailPage.routeName: (context) => const PostOrderDetailPage(),
  PostRequestPage.routeName: (context) => PostRequestPage(_getArgs(context)),
  MyPostResponsePage.routeName: (context) => const MyPostResponsePage(),
  WebViewPage.routeName: (context) => const WebViewPage(),
  VendorPostOrderDetailsPage.routeName: (_) =>
      const VendorPostOrderDetailsPage(),
  CustomerPostOrderDetailsPage.routeName: (context) =>
      CustomerPostOrderDetailsPage(_getArgs(context)),
  CustomerRegularOrderDetailsPage.routeName: (context) =>
      CustomerRegularOrderDetailsPage(_getArgs(context)),
  CustomerPostOrderDetailsFromRegularPage.routeName: (context) =>
      CustomerPostOrderDetailsFromRegularPage(_getArgs(context)),
  VendorPostOrderDetailsFromRegularPage.routeName: (context) =>
      VendorPostOrderDetailsFromRegularPage(_getArgs(context)),
  ChatScreen.routeName: (context) => ChatScreen(_getArgs(context)),
  CustomerAccountScreen.routeName: (context) => const CustomerAccountScreen(),
  IssueReportPage.routeName: (context) => const IssueReportPage(),
  DisputePage.routeName: (context) => DisputePage(_getArgs(context)),
  ContactSupportPage.routeName: (context) => const ContactSupportPage(),

  ///
  AppRoutes.verification.routeName: (context) => const VerificationScreen(),
  AppRoutes.otpVerification.routeName: (context) =>
      const OtpVerificationScreen(),
  AppRoutes.successful.routeName: (context) => const SuccessfulScreen(),
  AppRoutes.navigation.routeName: (context) => const NavigationScreen(),
  AppRoutes.walletTransactionHistory.routeName: (context) =>
      const WalletTransactionHistoryScreen(),
  AppRoutes.makePayment.routeName: (context) => const MakePaymentScreen(),
  AppRoutes.paymentOptions.routeName: (context) => const PaymentOptionsScreen(),
  AppRoutes.bankTransfer.routeName: (context) => const BankTransferScreen(),
  AppRoutes.walletTransactionHistoryFilter.routeName: (context) =>
      const WalletTransactionHistoryFilterScreen(),
  AppRoutes.mediaDisplay.routeName: (context) => const MediaDisplayPage(),
  AppRoutes.bankAccountDetails.routeName: (context) =>
      const BankAccountDetailsScreen(),
  AppRoutes.myServices.routeName: (context) => const MyServicesScreen(),
  AppRoutes.documentUpload.routeName: (context) => const DocumentUploadScreen(),
  AppRoutes.orderDetailsPage.routeName: (context) =>
      const OrderDetailsPageScreen(),
  AppRoutes.search.routeName: (context) => const SearchScreen(),
  AppRoutes.completeOrder.routeName: (context) => const CompleteOrderScreen(),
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
  bankTransfer,
  walletTransactionHistoryFilter,
  orderDetailsPage,
  chat,
  mediaDisplay,
  bankAccountDetails,
  myServices,
  documentUpload,
  search,
  completeOrder,
  ;

  String get routeName => '/${name.lowerCamelCaseToLowerSnakeCase}';
}
