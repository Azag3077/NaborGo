import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/page_indicator.dart';
import '../../constants/color_constants.dart';
import '../../data/enums.dart';
import '../verify_otp/components/otp.dart';
import 'providers/base_provider.dart';
import 'providers/customer_provider.dart';
import 'steps/basic_details.dart';
import 'steps/email.dart';
import 'steps/phone_details.dart';
import 'steps/profile_image_view.dart';
import 'vendor/components/bank_details_form_field.dart';
import 'vendor/components/form_fields_page.dart';

class RegPageArgs {
  const RegPageArgs({
    required this.role,
    required this.authType,
    this.phone,
    this.email,
    this.token,
    this.firstname,
    this.lastname,
    this.profilePhoto,
  });

  final Role role;
  final AuthType authType;
  final String? phone;
  final String? email;
  final String? token;
  final String? firstname;
  final String? lastname;
  final String? profilePhoto;
}

class RegistrationPage extends ConsumerStatefulWidget {
  const RegistrationPage({super.key});

  static const routeName = 'registration';

  @override
  ConsumerState<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends ConsumerState<RegistrationPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;
      final notifier = ref.read(registrationPageProvider.notifier);
      notifier.onEmailChanged(args.email);
      notifier.onPhoneChanged(args.phone);
      notifier.onFirstnameChanged(args.firstname);
      notifier.onLastnameChanged(args.lastname);
      notifier.updateProfilePhoto(args.profilePhoto);
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;

    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);
    final customerNotifier = ref.read(customerRegistrationProvider);

    final email = state.email ?? args.email;
    final firstname = state.firstname ?? args.firstname;
    final lastname = state.lastname ?? args.lastname;
    final phone = state.phone ?? args.phone;
    final profilePhoto = state.profilePhoto ?? args.profilePhoto;

    final children = <_PageComponent>[
      if (args.authType.isEmail) ...[
        _PageComponent(
          title: 'Add your email',
          widget: EmailView(email),
        ),
        _PageComponent(
          title: 'Verify your email',
          widget: VerifyOtpView(
            code: state.emailCode,
            provider: state.email ?? '',
            countdown: state.countdown,
            isLoading: state.isLoading,
            buttonText: 'Verify OTP',
            onChanged: notifier.onEmailCodeChanged,
            onCompleted: (_) => notifier.onVerifyCode(context, true),
            onSend: () => notifier.onSendVerification(context, true),
            onSkip: notifier.onSkip,
          ),
        ),
        _PageComponent(
          title: 'Add your basic details',
          widget: BasicDetailsView(
            firstname: firstname,
            lastname: lastname,
            isLoading: state.isLoading,
            onActionButton: notifier.moveToNext,
            onFirstnameChanged: notifier.onFirstnameChanged,
            onLastnameChanged: notifier.onLastnameChanged,
          ),
        ),
      ],
      _PageComponent(
        title: 'Add your phone number',
        widget: PhoneDetailsView(
          phone: phone,
          isLoading: state.isLoading,
          onPhoneChanged: notifier.onPhoneChanged,
          onActionButton: () =>
              notifier.onSendVerification(context, false, true),
        ),
      ),
      _PageComponent(
        title: 'Verify your phone number',
        widget: VerifyOtpView(
          code: state.phoneCode,
          provider: state.phone ?? '',
          countdown: state.countdown,
          isLoading: state.isLoading,
          buttonText: 'Verify Phone Number',
          onChanged: notifier.onPhoneCodeChanged,
          onCompleted: (_) => notifier.onVerifyCode(context, false),
          onSend: () => notifier.onSendVerification(context, false),
          onSkip: notifier.onSkip,
        ),
      ),
      _PageComponent(
        title: 'Add your profile photo',
        widget: ProfileImageView(
          profilePhoto: profilePhoto,
          onChanged: notifier.updateProfilePhoto,
          isLoading: state.isLoading,
          onActionButton: args.role == Role.vendor
              ? notifier.moveToNext
              : () => customerNotifier.registerCustomer(
                    context,
                    args.authType,
                    args.token,
                  ),
        ),
      ),
      if (args.role == Role.vendor) ...const [
        _PageComponent(
          title: 'Add your business details',
          widget: FormFieldsPage(),
          isCustomer: false,
        ),
        _PageComponent(
          title: 'Add your bank details',
          widget: BankDetailsFormField(),
          isCustomer: false,
        ),
      ]
    ];

    final title = children[state.index].title;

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
                  activeColor: epicBlue,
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
            child: Container(
              // child: SingleChildScrollView(
              // padding: EdgeInsets.symmetric(
              //   horizontal: 16.0.w,
              //   vertical: 24.0.h,
              // ),

              child: children[state.index].widget,
            ),
          ),
          bottomNavigationBar: children[state.index].isCustomer
              // ? const PrivacyPolicyText()
              ? null
              : null
          // : SafeArea(
          //     child: AppButton.filled(
          //       onPressed: canDisable()
          //           ? null
          //           : () => notifier.onActionButton(
          //                 context,
          //                 children[state.index].key,
          //                 widget.authType,
          //                 widget.token,
          //               ),
          //       padding: EdgeInsets.symmetric(vertical: 14.0.h),
          //       text: 'Continue',
          //     ),
          //   ).animateBaseButton(),
          ),
      // ),
    );
  }
}

class _PageComponent {
  const _PageComponent({
    required this.title,
    required this.widget,
    this.isCustomer = true,
  });

  final String title;
  final Widget widget;
  final bool isCustomer;
}
