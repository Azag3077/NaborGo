// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../components/app_buttons.dart';
// import '../../../components/buttons.dart';
// import '../../../components/page_indicator.dart';
// import '../../../components/text.dart';
// import '../../../constants/color_constants.dart';
// import '../../../core/extensions/animation.dart';
// import '../../../core/extensions/string.dart';
// import '../../../data/enums.dart';
// import '../../../utils/enums.dart';
// import '../../verify_otp/components/otp.dart';
// import '../components/form_field.dart';
// import '../steps/email.dart';
// import 'components/bank_details_form_field.dart';
// import 'components/form_fields_page.dart';
// import 'provider.dart';
//
// class VendorRegistrationScreen extends ConsumerStatefulWidget {
//   const VendorRegistrationScreen({
//     super.key,
//     required this.role,
//     required this.authType,
//     this.phoneNumber,
//     this.email,
//     this.token,
//   });
//
//   final Role role;
//   final AuthType authType;
//   final String? phoneNumber;
//   final String? email;
//   final String? token;
//
//   @override
//   ConsumerState<VendorRegistrationScreen> createState() =>
//       _VendorRegistrationScreenState();
// }
//
// class _VendorRegistrationScreenState
//     extends ConsumerState<VendorRegistrationScreen> {
//   final _emailController = TextEditingController();
//   final _codeController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _password2Controller = TextEditingController();
//   final _businessNameController = TextEditingController();
//   final _addressController = TextEditingController();
//   final _accountNumberController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     _emailController.text = widget.email ?? '';
//     _phoneController.text = widget.phoneNumber ?? '';
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final notifier = ref.read(vendorRegScreenProvider.notifier);
//       notifier.onEmailChanged(_emailController.text);
//       notifier.onPhoneChanged(_phoneController.text);
//     });
//   }
//
//   @override
//   void dispose() {
//     _emailController.dispose();
//     _codeController.dispose();
//     _phoneController.dispose();
//     _passwordController.dispose();
//     _password2Controller.dispose();
//     _businessNameController.dispose();
//     _addressController.dispose();
//     _accountNumberController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final state = ref.watch(vendorRegScreenProvider);
//     final notifier = ref.read(vendorRegScreenProvider.notifier);
//
//     final titles = <String>[
//       if (widget.authType.isEmail) ...[
//         'Add your email',
//         'Verify your email',
//       ],
//       'Add your phone number',
//       'Verify your phone number',
//       'Add your business details',
//       'Add your bank details',
//       'Create your password',
//     ];
//
//     final buttonTexts = <String>[
//       if (widget.authType.isEmail) ...[
//         'Create an account',
//         'Verify OTP',
//       ],
//       'Verify Phone Number',
//       'Verify OTP',
//       'Continue',
//       'Continue',
//       'Continue',
//     ];
//
//     final children = <MapEntry<VendorRegistrationScreenStep, Widget>>[
//       if (widget.authType.isEmail) ...[
//         MapEntry(
//           VendorRegistrationScreenStep.emailInput,
//           EmailView(
//             isLoading: false,
//             onActionButton: () {},
//             email: state.email ?? widget.email,
//             password1: 'state.password1',
//             password2: state.password2,
//             onEmailChanged: notifier.onEmailChanged,
//             onPassword1Changed: (_) {},
//             onPassword2Changed: (_) {},
//             obscurePassword: state.obscurePassword,
//             togglePasswordVisibility: () {},
//           ),
//         ),
//         MapEntry(
//           VendorRegistrationScreenStep.emailVerification,
//           VerifyOtpView(
//             provider: state.email,
//             countdown: state.countdown,
//             onChanged: notifier.onEmailCodeChanged,
//             onCompleted: (_) =>
//                 notifier.onVerifyCode(context, VerificationType.email),
//             onSend: () =>
//                 notifier.onSendVerification(context, VerificationType.email),
//             onSkip: () => notifier.onSkip(context),
//           ),
//         ),
//       ],
//       MapEntry(
//         VendorRegistrationScreenStep.phoneInput,
//         RegFormField(
//           type: FieldType.phone,
//           controller: _phoneController,
//           onChanged: notifier.onPhoneChanged,
//         ),
//       ),
//       MapEntry(
//         VendorRegistrationScreenStep.phoneVerification,
//         VerifyOtpView(
//           provider: state.phone,
//           countdown: state.countdown,
//           onChanged: notifier.onPhoneCodeChanged,
//           onCompleted: (_) =>
//               notifier.onVerifyCode(context, VerificationType.phone),
//           onSend: () =>
//               notifier.onSendVerification(context, VerificationType.phone),
//           onSkip: () => notifier.onSkip(context),
//         ),
//       ),
//       const MapEntry(
//         VendorRegistrationScreenStep.businessDetails,
//         FormFieldsPage(
//         ),
//       ),
//       const MapEntry(
//         VendorRegistrationScreenStep.bankDetails,
//         BankDetailsFormField(
//         ),
//       ),
//       MapEntry(
//         VendorRegistrationScreenStep.passwordInput,
//         RegFormField(
//           type: FieldType.password,
//           controller: _passwordController,
//           onChanged: notifier.onPassChanged,
//           obscureText: state.obscurePassword,
//           // suffixIcon: IconButton(
//           //   onPressed: notifier.toggleObscurePassword,
//           //   icon: SvgPicture.asset(
//           //     state.obscurePassword
//           //         ? Work4MeSvgAssets.eyeSlash
//           //         : Work4MeSvgAssets.eye,
//           //   ),
//           // ),
//         ),
//       ),
//     ];
//
//     final title = titles[state.index];
//     final buttonText = buttonTexts[state.index];
//
//     bool canDisable() {
//       final screen = children[state.index].key;
//
//       switch (screen) {
//         case VendorRegistrationScreenStep.emailInput:
//           return state.email.isNotEmail;
//         case VendorRegistrationScreenStep.emailVerification:
//           return state.emailCode.length != 4;
//         case VendorRegistrationScreenStep.phoneInput:
//           return state.phone.length != 11;
//         case VendorRegistrationScreenStep.phoneVerification:
//           return state.phoneCode.length != 4;
//         case VendorRegistrationScreenStep.businessDetails:
//           return state.businessName.isEmpty ||
//               state.services.toList().any((s) => s.name == null) ||
//               state.address.isEmpty ||
//               state.city == null ||
//               state.state == null;
//         case VendorRegistrationScreenStep.bankDetails:
//           return
//               state.bankName == null ||
//               state.accountNumber.length != 10;
//         case VendorRegistrationScreenStep.passwordInput:
//           return !state.password.isAppValidPassword;
//       }
//     }
//
//     return PopScope(
//       canPop: state.index == 0,
//       onPopInvokedWithResult: notifier.onPopInvokedWithResult,
//       child: Scaffold(
//         appBar: AppBar(
//           title: Column(
//             spacing: 4.0.w,
//             children: <Widget>[
//               FittedBox(
//                 child: Text('$title ${state.index + 1}/${children.length}'),
//               ),
//               PageIndicator(
//                 length: children.length,
//                 currentIndex: state.index,
//                 fill: true,
//                 height: 4.0.h,
//                 activeWidth: 20.0.w,
//                 spacing: 9.0.w,
//                 activeColor: epicBlue,
//                 inactiveColor: const Color(0xFFD3D2D4),
//                 inactiveBorderColor: const Color(0xFFD3D2D4),
//               ),
//             ],
//           ),
//           elevation: 1,
//           surfaceTintColor: Colors.transparent,
//           shadowColor: Colors.black.withValues(alpha: .4),
//         ),
//         body: SafeArea(
//           child: Column(
//             children: <Widget>[
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 16.0.w,
//                     vertical: 24.0.h,
//                   ),
//                   child: Column(
//                     spacing: 24.0.h,
//                     mainAxisSize: MainAxisSize.min,
//                     children: <Widget>[
//                       children[state.index].value,
//                       if (children[state.index].key !=
//                           VendorRegistrationScreenStep.businessDetails)
//                         CustomFilledButton(
//                           text: buttonText,
//                           isLoading: state.isLoading,
//                           isDisabled: canDisable(),
//                           onPressed: () => notifier.onActionButton(
//                             context,
//                             children[state.index].key,
//                             widget.authType,
//                             widget.token,
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//               if (children[state.index].key ==
//                   VendorRegistrationScreenStep.businessDetails)
//                 Container(
//                   width: double.infinity,
//                   constraints: const BoxConstraints(minHeight: 0),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     boxShadow: <BoxShadow>[
//                       BoxShadow(
//                         color: borderColor,
//                         spreadRadius: 2,
//                         blurRadius: 5,
//                         offset: const Offset(0, 3),
//                       ),
//                     ],
//                   ),
//                   padding: EdgeInsets.fromLTRB(16.0.w, 12.0.h, 16.0.w, 16.0.h),
//                   child: AppButton.filled(
//                     onPressed: canDisable()
//                         ? null
//                         : () => notifier.onActionButton(
//                               context,
//                               children[state.index].key,
//                               widget.authType,
//                               widget.token,
//                             ),
//                     padding: EdgeInsets.symmetric(vertical: 14.0.h),
//                     text: buttonText,
//                   ),
//                 ).animateBaseButton(),
//             ],
//           ),
//         ),
//         bottomNavigationBar:
//             state.index >= 2 ? null : const PrivacyPolicyText(),
//       ),
//     );
//   }
// }
