import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/page_indicator.dart';
import '../../components/text.dart';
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

    final children = <MapEntry<String, Widget>>[
      if (args.authType.isEmail) ...[
        MapEntry(
          'Add your email',
          EmailView(
            email: email,
            password1: state.password1,
            password2: state.password2,
            onEmailChanged: notifier.onEmailChanged,
            onPassword1Changed: notifier.onPassword1Changed,
            onPassword2Changed: notifier.onPassword2Changed,
            obscurePassword: state.obscurePassword,
            togglePasswordVisibility: notifier.togglePasswordVisibility,
            isLoading: state.isLoading,
            onActionButton: () => notifier.onSendVerification(
                context, VerificationType.email, true),
          ),
        ),
        MapEntry(
          'Verify your email',
          VerifyOtpView(
            code: state.emailCode,
            provider: state.email ?? '',
            countdown: state.countdown,
            isLoading: state.isLoading,
            buttonText: 'Verify OTP',
            onChanged: notifier.onEmailCodeChanged,
            onCompleted: (_) =>
                notifier.onVerifyCode(context, VerificationType.email),
            onSend: () =>
                notifier.onSendVerification(context, VerificationType.email),
            onSkip: notifier.onSkip,
          ),
        ),
        MapEntry(
          'Add your basic details',
          BasicDetailsView(
            firstname: firstname,
            lastname: lastname,
            isLoading: state.isLoading,
            onActionButton: notifier.moveToNext,
            onFirstnameChanged: notifier.onFirstnameChanged,
            onLastnameChanged: notifier.onLastnameChanged,
          ),
        ),
      ],
      MapEntry(
        'Add your phone number',
        PhoneDetailsView(
          phone: phone,
          isLoading: state.isLoading,
          onPhoneChanged: notifier.onPhoneChanged,
          onActionButton: () => notifier.onSendVerification(
              context, VerificationType.phone, true),
        ),
      ),
      MapEntry(
        'Verify your phone number',
        VerifyOtpView(
          code: state.phoneCode,
          provider: state.phone ?? '',
          countdown: state.countdown,
          isLoading: state.isLoading,
          buttonText: 'Verify Phone Number',
          onChanged: notifier.onPhoneCodeChanged,
          onCompleted: (_) =>
              notifier.onVerifyCode(context, VerificationType.phone),
          onSend: () =>
              notifier.onSendVerification(context, VerificationType.phone),
          onSkip: notifier.onSkip,
        ),
      ),
      MapEntry(
        'Add your profile photo',
        ProfileImageView(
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
        MapEntry(
          'Add your business details',
          FormFieldsPage(),
        ),
        MapEntry(
          'Add your bank details',
          BankDetailsFormField(),
        ),
      ]
    ];

    final title = children[state.index].key;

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
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: 16.0.w,
              vertical: 24.0.h,
            ),
            child: children[state.index].value,
          ),
        ),
        // bottomNavigationBar: false ? const PrivacyPolicyText() : SafeArea(
        //   child:  AppButton.filled(
        //             onPressed: canDisable()
        //                 ? null
        //                 : () => notifier.onActionButton(
        //                       context,
        //                       children[state.index].key,
        //                       widget.authType,
        //                       widget.token,
        //                     ),
        //             padding: EdgeInsets.symmetric(vertical: 14.0.h),
        //             text: buttonText,
        //           ),
        //         ).animateBaseButton(),
        ),
      // ),
    );
  }
}
