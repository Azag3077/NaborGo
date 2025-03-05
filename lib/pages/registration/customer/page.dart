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
import '../../verify_otp/components/otp.dart';
import '../components/form_field.dart';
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
  final _passwordController = TextEditingController();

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
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerRegScreenProvider);
    final notifier = ref.read(customerRegScreenProvider.notifier);

    final titles = <String>[
      if (widget.authType.isEmail) ...[
        'Add your email',
        'Verify your email',
        'Add your basic details',
      ],
      'Add your phone number',
      'Verify your phone number',
      'Add your basic details',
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
      'Continue',
    ];

    final children = <MapEntry<CustomerRegistrationScreenStep, Widget>>[
      if (widget.authType.isEmail) ...[
        MapEntry(
          CustomerRegistrationScreenStep.emailInput,
          RegFormField(
            type: FieldType.email,
            controller: _emailController,
            onChanged: notifier.onEmailChanged,
          ),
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
            onSkip: () => notifier.onSkip(context),
          ),
        ),
        MapEntry(
          CustomerRegistrationScreenStep.basicDetails,
          RegFormField(
            type: FieldType.name,
            controller: _firstnameController,
            controller2: _lastnameController,
            onChanged: notifier.onFirstnameChanged,
            onChanged2: notifier.onLastnameChanged,
          ),
        ),
      ],
      MapEntry(
        CustomerRegistrationScreenStep.phoneInput,
        RegFormField(
          type: FieldType.phone,
          controller: _phoneController,
          onChanged: notifier.onPhoneChanged,
        ),
      ),
      MapEntry(
        CustomerRegistrationScreenStep.phoneVerification,
        VerifyOtpView(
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
        CustomerRegistrationScreenStep.basicDetails,
        RegFormField(
          type: FieldType.name,
          controller: _firstnameController,
          controller2: _lastnameController,
          onChanged: notifier.onFirstnameChanged,
          onChanged2: notifier.onLastnameChanged,
        ),
      ),
      MapEntry(
        CustomerRegistrationScreenStep.passwordInput,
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
    final buttonText = buttonTexts[state.index];

    bool canDisable() {
      final screen = children[state.index].key;

      switch (screen) {
        case CustomerRegistrationScreenStep.emailInput:
          return state.email.isNotEmail;
        case CustomerRegistrationScreenStep.emailVerification:
          return state.emailCode.length != 4;
        case CustomerRegistrationScreenStep.basicDetails:
          return state.firstname.isEmpty || state.lastname.isEmpty;
        case CustomerRegistrationScreenStep.phoneInput:
          return state.phone.length != 11;
        case CustomerRegistrationScreenStep.phoneVerification:
          return state.phoneCode.length != 4;
        case CustomerRegistrationScreenStep.passwordInput:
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
