import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/buttons.dart';
import '../../../components/page_indicator.dart';
import '../../../components/text.dart';
import '../../../core/extensions/string.dart';
import '../../../data/enums.dart';
import '../../../utils/enums.dart';
import '../../../utils/validators.dart';
import '../../verify_otp/components/otp.dart';
import '../components/form_field.dart';
import '../provider.dart';
import '../steps/email.dart';
import 'provider.dart';

class CustomerRegistrationScreen extends ConsumerStatefulWidget {
  const CustomerRegistrationScreen({
    super.key,
    required this.role,
    required this.authType,
    this.phoneNumber,
    this.email,
    this.token,
    this.firstname,
    this.lastname,
  });

  final Role role;
  final AuthType authType;
  final String? phoneNumber;
  final String? email;
  final String? token;
  final String? firstname;
  final String? lastname;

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
  final _password1Controller = TextEditingController();
  final _password2Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email ?? '';
    _phoneController.text = widget.phoneNumber ?? '';
    _firstnameController.text = widget.firstname ?? '';
    _lastnameController.text = widget.lastname ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(customerRegScreenProvider.notifier);
      notifier.onEmailChanged(_emailController.text);
      notifier.onPhoneChanged(_phoneController.text);
      notifier.onFirstnameChanged(_firstnameController.text);
      notifier.onLastnameChanged(_lastnameController.text);
    });
  }

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _codeController.dispose();
    _phoneController.dispose();
    _password1Controller.dispose();
    _password2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerRegPageProvider);
    final notifier = ref.read(customerRegPageProvider.notifier);

    final titles = <String>[
      if (widget.authType.isEmail) ...[
        'Add your email',
        'Verify your email',
        'Add your basic details',
      ],
      'Add your phone number',
      'Verify your phone number',
      if (!widget.authType.isEmail) 'Add your basic details',
      'Create your password',
    ];

    final buttonTexts = <String>[
      if (widget.authType.isEmail) ...[
        'Create an account',
        'Verify OTP',
        'Continue',
      ],
      'Verify Phone Number',
      'Verify OTP',
      if (!widget.authType.isEmail) 'Continue',
      'Continue',
    ];

    final children = <MapEntry<CustomerRegistrationScreenStep, Widget>>[
      if (widget.authType.isEmail) ...[
        MapEntry(
          CustomerRegistrationScreenStep.emailInput,
          EmailView(widget.email),
        ),
        MapEntry(
          CustomerRegistrationScreenStep.emailVerification,
          VerifyOtpView(
            provider: state.email,
            countdown: state.countdown,
            onChanged: notifier.onEmailCodeChanged,
            onCompleted: (_) =>
                notifier.onVerifyCode(context, VerificationType.email),
            onSend: () =>
                notifier.onSendVerification(context, VerificationType.email),
          ),
        ),
      //   MapEntry(
      //     CustomerRegistrationScreenStep.basicDetails,
      //     RegFormField(
      //       type: FieldType.name,
      //       controller: _firstnameController,
      //       controller2: _lastnameController,
      //       onChanged: notifier.onFirstnameChanged,
      //       onChanged2: notifier.onLastnameChanged,
      //     ),
      //   ),
      ],
      // MapEntry(
      //   CustomerRegistrationScreenStep.phoneInput,
      //   RegFormField(
      //     type: FieldType.phone,
      //     controller: _phoneController,
      //     onChanged: notifier.onPhoneChanged,
      //   ),
      // ),
      // MapEntry(
      //   CustomerRegistrationScreenStep.phoneVerification,
      //   VerifyOtpView(
      //     provider: state.phone,
      //     countdown: state.countdown,
      //     onChanged: notifier.onPhoneCodeChanged,
      //     onCompleted: (_) =>
      //         notifier.onVerifyCode(context, VerificationType.phone),
      //     onSend: () =>
      //         notifier.onSendVerification(context, VerificationType.phone),
      //     onSkip: () => notifier.onSkip(context),
      //   ),
      // ),
      // if (!widget.authType.isEmail)
      //   MapEntry(
      //     CustomerRegistrationScreenStep.basicDetails,
      //     RegFormField(
      //       type: FieldType.name,
      //       controller: _firstnameController,
      //       controller2: _lastnameController,
      //       onChanged: notifier.onFirstnameChanged,
      //       onChanged2: notifier.onLastnameChanged,
      //     ),
      //   ),
      // MapEntry(
      //   CustomerRegistrationScreenStep.passwordInput,
      //   RegFormField(
      //     type: FieldType.password,
      //     controller: _password1Controller,
      //     onChanged: notifier.onPassChanged,
      //     obscureText: state.obscurePassword,
      //     // suffixIcon: IconButton(
      //     //   onPressed: notifier.toggleObscurePassword,
      //     //   icon: SvgPicture.asset(
      //     //     state.obscurePassword
      //     //         ? Work4MeSvgAssets.eyeSlash
      //     //         : Work4MeSvgAssets.eye,
      //     //   ),
      //     // ),
      //   ),
      // ),
    ];

    final title = titles[state.index];
    final buttonText = buttonTexts[state.index];

    bool canDisable() {
      final screen = children[state.index].key;

      switch (screen) {
        case CustomerRegistrationScreenStep.emailInput:
          final (p1, p2) = (state.password1, state.password2);
          print((p1, p2));
          final error = Validator.validatePassword2(p1, p2);
          return state.email.isNotEmail || error != null;
        case CustomerRegistrationScreenStep.emailVerification:
          return state.emailCode.length != 4;
        case CustomerRegistrationScreenStep.basicDetails:
          return state.firstname.isEmpty || state.lastname.isEmpty;
        case CustomerRegistrationScreenStep.phoneInput:
          return state.phone.length != 11;
        case CustomerRegistrationScreenStep.phoneVerification:
          return state.phoneCode.length != 4;
        case CustomerRegistrationScreenStep.passwordInput:
          return !state.password1.isAppValidPassword;
      }
    }

    return PopScope(
      canPop: state.index == 0,
      // onPopInvokedWithResult: notifier.onPopInvokedWithResult,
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
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: 16.0.w,
              vertical: 24.0.h,
            ),
            children: <Widget>[
              children[state.index].value,
              24.verticalSpace,
              CustomFilledButton(
                text: buttonText,
                isLoading: state.isLoading,
                onPressed: () => notifier.onActionButton(
                  context,
                  children[state.index].key,
                  widget.authType,
                  widget.token,
                ),
                isDisabled: canDisable(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const PrivacyPolicyText(),
      ),
    );
  }
}
