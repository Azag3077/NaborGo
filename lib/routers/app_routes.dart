import 'package:flutter/material.dart';

import '../components/in_app_web_view.dart';
import '../components/webview.dart';
import '../core/extensions/string.dart';
import '../pages/account/customer/page.dart';
import '../pages/booking_summary/page.dart';
import '../pages/contact_support/page.dart';
import '../pages/dispute/page.dart';
import '../pages/edit_profile/page.dart';
import '../pages/help_feed/page.dart';
import '../pages/issue_report/page.dart';
import '../pages/kyc_get_started/page.dart';
import '../pages/kyc_step_1_doc_type_selection/page.dart';
import '../pages/kyc_step_2_take_photo_intro/page.dart';
import '../pages/kyc_step_3_take_photo/page.dart';
import '../pages/kyc_step_4_confirm_photo/page.dart';
import '../pages/kyc_step_5_capture_face_id_intro/page.dart';
import '../pages/kyc_step_6_capture_face/page.dart';
import '../pages/kyc_step_7_confirm_face_id/page.dart';
import '../pages/login/page.dart';
import '../pages/my_post_response/page.dart';
import '../pages/notification/page.dart';
import '../pages/onboarding/page.dart';
import '../pages/order_details/page.dart';
import '../pages/password_manager/page.dart';
import '../pages/profile/page.dart';
import '../pages/rate_vendor/page.dart';
import '../pages/registration/page.dart';
import '../pages/reset_password/page.dart';
import '../pages/select_signup_type/page.dart';
import '../pages/select_user_type/screen.dart';
import '../pages/splash_screen/page.dart';
import '../pages/vendor_profile/page.dart';
import '../pages/vendors/page.dart';
import '../pages/verify_otp/page.dart';
import '../screens/bank_account_details/bank_account_details_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/complete_order/screen.dart';
import '../screens/document_upload/document_upload_screen.dart';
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
  // '/': (context) => const KycGetStartedPage(),
  OnboardingScreen.routeName: (context) => const OnboardingScreen(),
  SelectUserTypeScreen.routeName: (context) =>
      SelectUserTypeScreen(_getArgs(context) ?? false),
  LoginScreen.routeName: (context) => const LoginScreen(),
  SelectSignupType.routeName: (context) => const SelectSignupType(),
  RegistrationPage.routeName: (context) => const RegistrationPage(),
  ResetPasswordScreen.routeName: (context) => const ResetPasswordScreen(),
  KycGetStartedPage.routeName: (context) => const KycGetStartedPage(),
  KycStep1DocTypeSelectionPage.routeName: (context) =>
      const KycStep1DocTypeSelectionPage(),
  KycStep2TakePhotoIntroPage.routeName: (context) =>
      const KycStep2TakePhotoIntroPage(),
  KycStep3TakePhotoPage.routeName: (context) => const KycStep3TakePhotoPage(),
  KycStep4ConfirmYourPhotoPage.routeName: (context) =>
      const KycStep4ConfirmYourPhotoPage(),
  KycStep5CaptureFaceIdIntroPage.routeName: (context) =>
      const KycStep5CaptureFaceIdIntroPage(),
  KycStep6TakeCaptureFacePage.routeName: (context) =>
      const KycStep6TakeCaptureFacePage(),
  VerifyOtpPage.routeName: (context) => const VerifyOtpPage(),
  KycStep7ConfirmFaceIdPage.routeName: (context) =>
      const KycStep7ConfirmFaceIdPage(),
  NotificationPage.routeName: (context) => const NotificationPage(),
  EditProfileScreen.routeName: (context) => const EditProfileScreen(),
  ProfileScreen.routeName: (context) => const ProfileScreen(),
  PasswordManager.routeName: (context) => const PasswordManager(),
  HelpFeedPage.routeName: (context) => const HelpFeedPage(),
  BookingSummaryPage.routeName: (context) => const BookingSummaryPage(),
  VendorsPage.routeName: (context) => const VendorsPage(),
  VendorProfilePage.routeName: (context) => const VendorProfilePage(),
  RateVendorPage.routeName: (context) => RateVendorPage(),
  MyPostResponsePage.routeName: (context) => const MyPostResponsePage(),
  WebViewPage.routeName: (context) => const WebViewPage(),
  OrderDetailsPageBuilder.routeName: (context) =>
      OrderDetailsPageBuilder(_getArgs(context)),
  ChatScreen.routeName: (context) => ChatScreen(_getArgs(context)),
  CustomerAccountScreen.routeName: (context) => const CustomerAccountScreen(),
  IssueReportPage.routeName: (context) => const IssueReportPage(),
  DisputePage.routeName: (context) => DisputePage(_getArgs(context)),
  ContactSupportPage.routeName: (context) => const ContactSupportPage(),
  InAppWebViewPage.routeName: (context) => InAppWebViewPage(_getArgs(context)),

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
  AppRoutes.bankAccountDetails.routeName: (context) =>
      const BankAccountDetailsScreen(),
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
