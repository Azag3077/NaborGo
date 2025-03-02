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
import '../components/form_field.dart';
import '../components/verify_otp_view.dart';
import 'provider.dart';

class CustomerRegistrationScreen extends ConsumerStatefulWidget {
  const CustomerRegistrationScreen({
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(customerRegScreenProvider.notifier);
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
      'Create your password',
    ];

    final children = <Widget>[
      if (widget.authType.isEmail) ...[
        RegFormField(
          type: FieldType.email,
          controller: _emailController,
          onChanged: notifier.onEmailChanged,
        ),
        Verify(
          provider: state.email,
          countdown: state.countdown,
          onChanged: notifier.onEmailCodeChanged,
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
        onChanged: notifier.onPhoneCodeChanged,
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
      if (widget.authType.isEmail) {
        if (state.index == 0) return state.email.isNotEmail;
        if (state.index == 1) return state.phoneCode.length != 4;
        if (state.index == 2) {
          return state.firstname.isEmpty || state.lastname.isEmpty;
        }
        if (state.index == 3) return state.phone.length != 11;
        if (state.index == 4) return state.phoneCode.length != 4;
        if (state.index == 5) return !state.password.isAppValidPassword;
      } else {
        if (state.index == 0) return state.phone.length != 11;
        if (state.index == 1) return state.phoneCode.length != 4;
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
