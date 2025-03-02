// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
//
// import '../../../../components/app_bar.dart';
// import '../../../../components/buttons.dart';
// import '../../../../components/layout.dart';
// import '../../../../components/text_fields.dart';
// import '../../../../constants/asset_path.dart';
// import '../../../../constants/text_constants.dart';
// import '../../../../utils/validators.dart';
// import '../../../data/enums.dart';
// import 'provider.dart';
//
// class CustomerRegistrationScreen extends ConsumerWidget {
//   const CustomerRegistrationScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final state = ref.watch(customerRegistrationNotifierProvider);
//     final notifier = ref.read(customerRegistrationNotifierProvider.notifier);
//
//     return Scaffold(
//       appBar: const CustomAppBar(
//         title: Work4MeText.customerReg,
//         subtitle: Work4MeText.customerRegSub,
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(20.sp),
//         child: Column(
//           children: <Widget>[
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: <Widget>[
//                   Expanded(
//                     child: SingleChildScrollView(
//                       child: Form(
//                         key: notifier.formKey,
//                         child: Column(
//                           children: <Widget>[
//                             CustomTextFormField(
//                               labelText: Work4MeText.firstName,
//                               hintText: Work4MeText.firstName,
//                               controller: notifier.firstNameController,
//                               keyboardType: TextInputType.emailAddress,
//                               textInputAction: TextInputAction.next,
//                               validator: Validator.validateName,
//                               isValidated: state.form1IsValidated,
//                               textCapitalization: TextCapitalization.words,
//                             ),
//                             CustomTextFormField(
//                               labelText: Work4MeText.lastName,
//                               hintText: Work4MeText.lastName,
//                               controller: notifier.lastNameController,
//                               keyboardType: TextInputType.name,
//                               textInputAction: TextInputAction.next,
//                               textCapitalization: TextCapitalization.words,
//                               validator: Validator.validateName,
//                               isValidated: state.form1IsValidated,
//                             ),
//                             CustomTextFormField(
//                               labelText: Work4MeText.email,
//                               hintText: 'example@gmail.com',
//                               controller: notifier.emailController,
//                               keyboardType: TextInputType.emailAddress,
//                               textInputAction: TextInputAction.next,
//                               validator: Validator.validateEmail,
//                               isValidated: state.form1IsValidated,
//                             ),
//                             CustomTextFormField(
//                               labelText: 'Phone Number',
//                               keyboardType: TextInputType.phone,
//                               controller: notifier.phoneNumberController,
//                               textInputAction: TextInputAction.next,
//                               maxLength: 11,
//                               inputFormatters: [
//                                 FilteringTextInputFormatter.digitsOnly
//                               ],
//                             ),
//                             CustomTextFormField(
//                               labelText: Work4MeText.createPassword,
//                               controller: notifier.password1Controller,
//                               textInputAction: TextInputAction.next,
//                               validator: Validator.validatePassword1,
//                               isValidated: state.form1IsValidated,
//                               obscureText: state.obscureText,
//                               suffixIcon: IconButton(
//                                 onPressed: notifier.toggleObscureText,
//                                 icon: SvgPicture.asset(state.obscureText
//                                     ? Work4MeSvgAssets.eyeSlash
//                                     : Work4MeSvgAssets.eye),
//                               ),
//                             ),
//                             CustomTextFormField(
//                               labelText: Work4MeText.confirmPassword,
//                               controller: notifier.password2Controller,
//                               textInputAction: TextInputAction.done,
//                               validator: (value) => Validator.validatePassword2(
//                                   value, notifier.password1Controller.text),
//                               isValidated: state.form1IsValidated,
//                               obscureText: state.obscureText,
//                               suffixIcon: IconButton(
//                                 onPressed: notifier.toggleObscureText,
//                                 icon: SvgPicture.asset(state.obscureText
//                                     ? Work4MeSvgAssets.eyeSlash
//                                     : Work4MeSvgAssets.eye),
//                               ),
//                             ),
//                             TermsAndConditionLayout(
//                               value: state.checkboxValue,
//                               isValidated: state.form1IsValidated,
//                               onHypertextTap: () {},
//                               onPressed: notifier.toggleCheckbox,
//                             ),
//                             SizedBox(height: 40.h),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 12.0.h),
//             Row(
//               children: <Widget>[
//                 Expanded(
//                   child: CustomFilledButton(
//                     text: Work4MeText.register,
//                     isDisabled: notifier.shouldDisable1,
//                     onPressed: () => notifier.onCustomerRegister(context),
//                     disabledToastMessage: 'Please fill all fields',
//                   ),
//                 ),
//                 SizedBox(width: 12.0.w),
//                 Expanded(
//                   child: CustomOutlinedButton(
//                     text: 'Skip for now',
//                     onPressed: () => notifier.onSkip(context, Role.customer),
//                   ),
//                 ),
//               ],
//             ),
//           ],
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
import '../page_views/email.dart';
import '../page_views/verify.dart';
import '../provider.dart';

class RegPageArgs {
  const RegPageArgs({
    required this.role,
    required this.regWithEmail,
  });

  final Role role;
  final bool regWithEmail;
}

class CustomerRegistrationScreen extends ConsumerStatefulWidget {
  const CustomerRegistrationScreen({super.key});

  static const routeName = 'registration';

  @override
  ConsumerState<CustomerRegistrationScreen> createState() =>
      _CustomerRegistrationScreenState();
}

class _CustomerRegistrationScreenState
    extends ConsumerState<CustomerRegistrationScreen> {
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;
      final notifier = ref.read(registrationScreenProvider.notifier);
      notifier.initialize(args.regWithEmail);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registrationScreenProvider);
    final notifier = ref.read(registrationScreenProvider.notifier);
    final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;

    final titles = <String>[
      if (args.regWithEmail) ...[
        'Add your email',
        'Verify your email',
        'Add your basic details',
      ],
      'Add your phone number',
      'Verify your phone number',
      'Create your password',
    ];

    final children = <Widget>[
      if (args.regWithEmail) ...[
        RegFormField(
          type: FieldType.email,
          controller: _emailController,
          onChanged: notifier.onEmailChanged,
        ),
        Verify(
          provider: state.email,
          countdown: state.countdown,
          onChanged: notifier.onCodeChanged,
          onCompleted: (_) => notifier.onVerifyCode(context),
          onSend: () => notifier.onSendVerification(context),
          onSkip: () => notifier.onSkip(context),
        ),
        RegFormField(
          type: FieldType.name,
          controller: _firstnameController,
          controller2: _lastnameController,
          onChanged: notifier.onFirstnameChanged,
          onChanged2: notifier.onLastnameChanged,
        ),
      ],
      RegFormField(
        type: FieldType.phone,
        controller: _phoneController,
        onChanged: notifier.onPhoneChanged,
      ),
      Verify(
        provider: state.phone,
        countdown: state.countdown,
        onChanged: notifier.onCodeChanged,
        onCompleted: (_) => notifier.onVerifyCode(context),
        onSend: () => notifier.onSendVerification(context),
        onSkip: () => notifier.onSkip(context),
      ),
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
    ];

    final title = titles[state.index];

    bool canDisable() {
      if (args.regWithEmail) {
        if (state.index == 0) return state.email.isNotEmail;
        if (state.index == 1) return state.code.length != 4;
        if (state.index == 2) {
          return state.firstname.isEmpty || state.lastname.isEmpty;
        }
        if (state.index == 3) return state.phone.length != 11;
        if (state.index == 4) return state.code.length != 4;
        if (state.index == 5) return !state.password.isAppValidPassword;
      } else {
        if (state.index == 0) return state.phone.length != 11;
        if (state.index == 1) return state.code.length != 4;
        if (state.index == 2) return !state.password.isAppValidPassword;
      }
      return false;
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
              children[state.index],
              CustomFilledButton(
                text: title,
                onPressed: () => notifier.onActionButton(context),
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
