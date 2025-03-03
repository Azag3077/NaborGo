// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../components/app_bar.dart';
// import '../../../../components/buttons.dart';
// import '../../../../constants/text_constants.dart';
// import '../../../data/enums.dart';
// import 'components/document_page.dart';
// import 'components/form_fields_page.dart';
// import 'components/registration_form_fields.dart';
// import 'provider.dart';
//
// class VendorRegistrationScreen extends ConsumerWidget {
//   const VendorRegistrationScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final state = ref.watch(vendorRegistrationNotifierProvider);
//     final notifier = ref.read(vendorRegistrationNotifierProvider.notifier);
//
//     return PopScope(
//       canPop: state.pageIndex == 0,
//       onPopInvoked: (_) => notifier.gotoPreviousPage(),
//       child: Scaffold(
//         appBar: CustomAppBar(
//           title: Work4MeText.vendorReg,
//           subtitle: Work4MeText.vendorRegSub,
//           onArrowBack: () => notifier.onArrowBack(context),
//           actions: <Widget>[
//             Padding(
//               padding: EdgeInsets.only(right: 12.0.h),
//               child: Text('${state.pageIndex + 1}/3'),
//             ),
//           ],
//         ),
//         body: Padding(
//           padding: EdgeInsets.all(20.sp),
//           child: Column(
//             children: <Widget>[
//               Expanded(
//                 child: PageView(
//                   controller: notifier.pageController,
//                   physics: const NeverScrollableScrollPhysics(),
//                   onPageChanged: notifier.updatePageIndex,
//                   children: const <Widget>[
//                     RegistrationFormFields(),
//                     FormFieldsPage(),
//                     DocumentPage(),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 12.0.h),
//               Row(
//                 children: <Widget>[
//                   Expanded(
//                     child: CustomFilledButton(
//                       text: Work4MeText.continueStr,
//                       isDisabled: notifier.shouldDisable2,
//                       onPressed: () => notifier.onContinue(context),
//                     ),
//                   ),
//                   SizedBox(width: 12.0.w),
//                   Expanded(
//                     child: CustomOutlinedButton(
//                       text: 'Skip for now',
//                       onPressed: () => notifier.onSkip(context, Role.vendor),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/buttons.dart';
import '../../../components/page_indicator.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/string.dart';
import '../../../data/enums.dart';
import '../../../utils/enums.dart';
import '../components/form_field.dart';
import '../components/verify_otp_view.dart';
import 'components/bank_details_form_field.dart';
import 'components/form_fields_page.dart';
import 'provider.dart';

class VendorRegistrationScreen extends ConsumerStatefulWidget {
  const VendorRegistrationScreen({
    super.key,
    required this.role,
    required this.authType,
    this.phoneNumber,
    this.email,
  });

  final Role role;
  final AuthType authType;
  final String? phoneNumber;
  final String? email;

  static const routeName = 'registration';

  @override
  ConsumerState<VendorRegistrationScreen> createState() =>
      _CustomerRegistrationScreenState();
}

class _CustomerRegistrationScreenState
    extends ConsumerState<VendorRegistrationScreen> {
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _accountNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email ?? '';
    _phoneController.text = widget.phoneNumber ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(vendorRegScreenProvider.notifier);
      notifier.initialize(widget.authType);
    });
  }

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _codeController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _businessNameController.dispose();
    _addressController.dispose();
    _accountNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vendorRegScreenProvider);
    final notifier = ref.read(vendorRegScreenProvider.notifier);

    final titles = <String>[
      if (widget.authType.isEmail) ...[
        'Add your email',
        'Verify your email',
      ],
      'Add your phone number',
      'Verify your phone number',
      'Add your business details',
      'Add your bank details',
      'Create your password',
    ];

    final children = <MapEntry<VendorRegistrationScreenStep, Widget>>[
      if (widget.authType.isEmail) ...[
        MapEntry(
          VendorRegistrationScreenStep.emailInput,
          RegFormField(
            type: FieldType.email,
            controller: _emailController,
            onChanged: notifier.onEmailChanged,
          ),
        ),
        MapEntry(
          VendorRegistrationScreenStep.emailVerification,
          Verify(
            provider: state.email,
            countdown: state.countdown,
            onChanged: notifier.onEmailCodeChanged,
            onCompleted: (_) =>
                notifier.onVerifyCode(context, VerificationType.email),
            onSend: () =>
                notifier.onSendVerification(context, VerificationType.email),
            onSkip: () => notifier.onSkip(context),
          ),
        ),
      ],
      MapEntry(
        VendorRegistrationScreenStep.phoneInput,
        RegFormField(
          type: FieldType.phone,
          controller: _phoneController,
          onChanged: notifier.onPhoneChanged,
        ),
      ),
      MapEntry(
        VendorRegistrationScreenStep.phoneVerification,
        Verify(
          provider: state.phone,
          countdown: state.countdown,
          onChanged: notifier.onPhoneCodeChanged,
          onCompleted: (_) =>
              notifier.onVerifyCode(context, VerificationType.phone),
          onSend: () =>
              notifier.onSendVerification(context, VerificationType.phone),
          onSkip: () => notifier.onSkip(context),
        ),
      ),
      MapEntry(
        VendorRegistrationScreenStep.businessDetails,
        FormFieldsPage(
          businessNameController: _businessNameController,
          addressController: _addressController,
        ),
      ),
      MapEntry(
        VendorRegistrationScreenStep.bankDetails,
        BankDetailsFormField(
          bankName: state.bankName,
          controller: _accountNumberController,
          onChanged: notifier.onPhoneChanged,
        ),
      ),
      MapEntry(
        VendorRegistrationScreenStep.passwordInput,
        RegFormField(
          type: FieldType.password,
          controller: _passwordController,
          onChanged: notifier.onPassChanged,
          obscureText: state.obscurePassword,
          suffixIcon: IconButton(
            onPressed: notifier.toggleObscurePassword,
            icon: SvgPicture.asset(
              state.obscurePassword
                  ? Work4MeSvgAssets.eyeSlash
                  : Work4MeSvgAssets.eye,
            ),
          ),
        ),
      ),
    ];

    final title = titles[state.index];

    bool canDisable() {
      final screen = children[state.index].key;

      switch (screen) {
        case VendorRegistrationScreenStep.emailInput:
          return state.email.isNotEmail;
        case VendorRegistrationScreenStep.emailVerification:
          return state.emailCode.length != 4;
        case VendorRegistrationScreenStep.phoneInput:
          return state.phone.length != 11;
        case VendorRegistrationScreenStep.phoneVerification:
          return state.phoneCode.length != 4;
        case VendorRegistrationScreenStep.businessDetails:
          return state.businessName.isEmpty ||
            // state.services.isEmpty ||
            state.address.isEmpty ||
            state.city == null ||
            state.state == null;
        case VendorRegistrationScreenStep.bankDetails:
          return state.bankName == null || state.accountNumber.length != 10;
        case VendorRegistrationScreenStep.passwordInput:
          return !state.password.isAppValidPassword;
      }
    }

    return PopScope(
      canPop: state.index == 0,
      onPopInvokedWithResult: notifier.onPopInvokedWithResult,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            spacing: 4.0.w,
            children: <Widget>[
              FittedBox(
                child: Text('$title ${state.index + 1}/${children.length}'),
              ),
              PageIndicator(
                length: children.length,
                currentIndex: state.index,
                fill: true,
                height: 4.0.h,
                activeWidth: 20.0.w,
                spacing: 9.0.w,
                activeColor: const Color(0xFF8BB7F9),
                inactiveColor: const Color(0xFFD3D2D4),
                inactiveBorderColor: const Color(0xFFD3D2D4),
              ),
            ],
          ),
          elevation: 1,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.black.withValues(alpha: .4),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(24.0.sp),
          child: Column(
            spacing: 24.0.h,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              children[state.index].value,
              CustomFilledButton(
                text: title,
                onPressed: () => notifier.onActionButton(context, children[state.index].key),
                isDisabled: canDisable(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 32.0.w,
            vertical: 24.0.h,
          ),
          child: Text(
            'By using Work For Me, you agree to the Terms and Privacy Policy.',
            style: Work4MeTextStyle.caption1Regular,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
