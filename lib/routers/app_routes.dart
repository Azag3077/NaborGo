import 'package:flutter/material.dart';

import '../components/in_app_web_view.dart';
import '../components/webview.dart';
import '../core/extensions/string.dart';
import '../pages/account/page.dart';
import '../pages/account_deletion/page.dart';
import '../pages/contact_support/page.dart';
import '../pages/current_vendor_profile/page.dart';
import '../pages/customer_identity_verification/page.dart';
import '../pages/customer_identity_verification/steps/step1_bank_details/page.dart';
import '../pages/customer_identity_verification/steps/step2_id_capture/page.dart';
import '../pages/customer_identity_verification/steps/step2_id_document/page.dart';
import '../pages/customer_identity_verification/steps/step3_face_photo/page.dart';
import '../pages/customer_identity_verification/steps/step4_bvn/page.dart';
import '../pages/dispute/page.dart';
import '../pages/edit_profile/page.dart';
import '../pages/helper_profile_preview/page.dart';
import '../pages/issue_report/page.dart';
import '../pages/kyc/page.dart';
import '../pages/kyc/steps/step1_doc_type/page.dart';
import '../pages/kyc/steps/step_2a_take_photo_intro/page.dart';
import '../pages/kyc/steps/step_2b_take_photo/page.dart';
import '../pages/kyc/steps/step_3_confirm_id_photos/page.dart';
import '../pages/kyc/steps/step_4a_capture_face_id_intro/page.dart';
import '../pages/kyc/steps/step_4b_capture_face/page.dart';
import '../pages/kyc/steps/step_5_confirm_face_id/page.dart';
import '../pages/kyc/steps/step_6_bvn/page.dart';
import '../pages/login/page.dart';
import '../pages/notification/page.dart';
import '../pages/onboarding/page.dart';
import '../pages/password_manager/page.dart';
import '../pages/post_and_regular_order_details/page.dart';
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
import '../screens/chat/chat_screen.dart';
import '../screens/navigation_bar_screen/screen.dart';
import '../screens/otp_verification_screen/screen.dart';
import '../screens/search_screen/search_screen.dart';
import '../screens/blocked_users_screen.dart';

export 'router.dart';

T _getArgs<T>(BuildContext context) =>
    ModalRoute.of(context)!.settings.arguments as T;

Map<String, WidgetBuilder> appRoutes = <String, WidgetBuilder>{
  '/': (context) => const SplashScreen(),
  OnboardingScreen.routeName: (context) => const OnboardingScreen(),
  SelectUserTypeScreen.routeName: (context) =>
      SelectUserTypeScreen(_getArgs(context) ?? false),
  LoginScreen.routeName: (context) => const LoginScreen(),
  SelectSignupType.routeName: (context) => const SelectSignupType(),
  RegistrationPage.routeName: (context) => const RegistrationPage(),
  ResetPasswordScreen.routeName: (context) => const ResetPasswordScreen(),
  KycGetStartedPage.routeName: (context) =>
      KycGetStartedPage(_getArgs(context)),
  KycStep1DocTypeSelectionPage.routeName: (context) =>
      const KycStep1DocTypeSelectionPage(),
  KycStep2aTakePhotoIntroPage.routeName: (context) =>
      const KycStep2aTakePhotoIntroPage(),
  KycStep2bTakePhotoPage.routeName: (context) => const KycStep2bTakePhotoPage(),
  KycStep3ConfirmYourPhotoPage.routeName: (context) =>
      const KycStep3ConfirmYourPhotoPage(),
  KycStep4aCaptureFaceIdIntroPage.routeName: (context) =>
      const KycStep4aCaptureFaceIdIntroPage(),
  KycStep4bTakeCaptureFacePage.routeName: (context) =>
      const KycStep4bTakeCaptureFacePage(),
  VerifyOtpPage.routeName: (context) => const VerifyOtpPage(),
  KycStep5ConfirmFaceIdPage.routeName: (context) =>
      const KycStep5ConfirmFaceIdPage(),
  KycStep6BvnPage.routeName: (context) => const KycStep6BvnPage(),
  NotificationPage.routeName: (context) => const NotificationPage(),
  EditProfileScreen.routeName: (context) => const EditProfileScreen(),
  ProfileScreen.routeName: (context) => const ProfileScreen(),
  PasswordManager.routeName: (context) {
    final args = _getArgs<Map<String, String>?>(context);
    final email = args?['email'];
    final code = args?['code'];
    return PasswordManager(code: code, email: email);
  },
  VendorsPage.routeName: (context) => const VendorsPage(),
  VendorProfilePage.routeName: (context) => const VendorProfilePage(),
  RateVendorPage.routeName: (context) => RateVendorPage(),
  WebViewPage.routeName: (context) => const WebViewPage(),
  OrderDetailsPageBuilder.routeName: (context) =>
      OrderDetailsPageBuilder(_getArgs(context)),
  ChatScreen.routeName: (context) => ChatScreen(_getArgs(context)),
  AccountScreen.routeName: (context) => const AccountScreen(),
  AccountDeletionPage.routeName: (context) => const AccountDeletionPage(),
  IssueReportPage.routeName: (context) => const IssueReportPage(),
  DisputePage.routeName: (context) => DisputePage(_getArgs(context)),
  ContactSupportPage.routeName: (context) => const ContactSupportPage(),
  CurrentVendorProfilePage.routeName: (context) =>
      const CurrentVendorProfilePage(),
  InAppWebViewPage.routeName: (context) => InAppWebViewPage(_getArgs(context)),
  HelperProfilePreviewPage.routeName: (context) =>
      HelperProfilePreviewPage(_getArgs(context)),
  SearchScreen.routeName: (_) => const SearchScreen(),
  BlockedUsersScreen.routeName: (_) => const BlockedUsersScreen(),
  CustomerIdentityVerificationPage.routeName: (context) =>
      CustomerIdentityVerificationPage(initialDocument: _getArgs(context)),
  CustomerVerificationStep1BankDetailsPage.routeName: (_) =>
      const CustomerVerificationStep1BankDetailsPage(),
  CustomerVerificationStep2IdDocumentPage.routeName: (_) =>
      const CustomerVerificationStep2IdDocumentPage(),
  CustomerVerificationStep2IdCapturePage.routeName: (_) =>
      const CustomerVerificationStep2IdCapturePage(),
  CustomerVerificationStep3FacePhotoPage.routeName: (_) =>
      const CustomerVerificationStep3FacePhotoPage(),
  CustomerVerificationStep4BvnPage.routeName: (_) =>
      const CustomerVerificationStep4BvnPage(),

  ///
  AppRoutes.otpVerification.routeName: (context) =>
      const OtpVerificationScreen(),
  AppRoutes.navigation.routeName: (context) => const NavigationScreen(),
};

enum AppRoutes {
  otpVerification,
  navigation,
  bankAccountDetails,
  myServices,
  ;

  String get routeName => '/${name.lowerCamelCaseToLowerSnakeCase}';
}
