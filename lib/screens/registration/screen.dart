import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/page_indicator.dart';
import '../../constants/text_style_constants.dart';
import '../../data/enums.dart';
import '../verification_screen/screen.dart';
import 'customer/screen.dart';
import 'page_views/email.dart';
import 'page_views/verify.dart';
import 'provider.dart';
import 'vendor/screen.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  static const routeName = 'registration';

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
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
        final role = ModalRoute.of(context)!.settings.arguments as Role;

        if (role == Role.customer) {
          return const CustomerRegistrationScreen();
        }
        return const VendorRegistrationScreen();
      },
    );

    // return VerificationScreen();

    final state = ref.watch(registrationScreenProvider);
    final notifier = ref.watch(registrationScreenProvider.notifier);

    const cond = true;

    final titles = <String>[
      if (cond) ...[
        'Add your email',
        'Verify your email',
        'Add your basic details',
      ],
      'Add your phone number',
      'Verify your phone number',
      'Create your password',
    ];

    final children = <Widget>[
      if (cond) ...[
        RegFormField(
          type: FieldType.email,
          controller: _emailController,
          onChanged: notifier.onEmailChanged,
        ),
        Verify(
          provider: state.email,
        ),
      ],
      RegFormField(
        type: FieldType.phone,
        controller: _phoneController,
        onChanged: notifier.onPhoneChanged,
      ),
      RegFormField(
        type: FieldType.password,
        controller: _passwordController,
        onChanged: notifier.onPassChanged,
      ),
    ];

    final title = titles[state.index];

    return PopScope(
      canPop: state.index == 0,
      onPopInvokedWithResult: (_, __) => notifier.onPageChanged(-1),
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            children: <Widget>[
              Text('$title ${state.index + 1}/${children.length}'),
              4.0.verticalSpace,
              PageIndicator(
                length: children.length,
                currentIndex: 0,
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
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              child: children[state.index],
            ),
            // Expanded(
            //   child: PageView(
            //     controller: _controller,
            //     // physics: const NeverScrollableScrollPhysics(),
            //     onPageChanged: notifier.onPageChanged,
            //     children: children,
            //   ),
            // ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0.sp),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    CustomFilledButton(
                      text: title,
                      radius: 12.0.r,
                      onPressed: () => notifier.onActionButton(context, cond),
                      isDisabled: notifier.canDisable(cond),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.0.w),
                      child: Text(
                        'By using Work For Me, you agree to the Terms and Privacy Policy.',
                        style: Work4MeTextStyle.caption1Regular,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            24.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}
