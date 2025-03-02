import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/buttons.dart';
import '../../components/page_indicator.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/string.dart';
import '../../data/enums.dart';
import 'customer/screen.dart';
import 'page_views/email.dart';
import 'page_views/verify.dart';
import 'provider.dart';
import 'vendor/screen.dart';

class RegPageArgs {
  const RegPageArgs({
    required this.role,
    required this.regWithEmail,
  });

  final Role role;
  final bool regWithEmail;
}

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  static const routeName = 'registration';

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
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
    Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;

        if (args.role == Role.customer) {
          return const CustomerRegistrationScreen();
        }
        return const VendorRegistrationScreen();
      },
    );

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
// <<<<<<< HEAD
        onCompleted: (_) => notifier.onVerifyCode(context),
        onSend: () => notifier.onSendVerification(context),
// =======
//         onCompleted: (_) =>
//             notifier.onCodeCompleted(context, VerificationType.phone),
//         onSend: () => notifier.onSend(context, VerificationType.phone),
// >>>>>>> 88b749496a7498c01a0d58f6603fcf1bf4412194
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
            children: <Widget>[
              FittedBox(
                child: Text('$title ${state.index + 1}/${children.length}'),
              ),
              4.0.verticalSpace,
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
