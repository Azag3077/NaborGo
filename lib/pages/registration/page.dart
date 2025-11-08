import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/page_indicator.dart';
import '../../constants/color_constants.dart';
import '../../data/enums.dart';
import 'form_fields/bank_details.dart';
import 'form_fields/basic_details.dart';
import 'form_fields/business_details.dart';
import 'form_fields/email.dart';
import 'form_fields/phone_details.dart';
import 'form_fields/profile_image_view.dart';
import 'form_fields/verify_code_view.dart';
import 'providers/base.dart';
import 'providers/vendor.dart';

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
      notifier.initializeAuthType(args.authType);
      notifier.initializeToken(args.token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;

    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);

    /// Keep it from disposing until this very page is popped off.
    ref.watch(vendorRegistrationProvider);

    final children = <_PageModel>[
      if (args.authType.isEmail) ...[
        _PageModel(
          title: 'Add your email',
          widget: EmailView(args.email),
        ),
        const _PageModel(
          title: 'Verify your email',
          widget: VerifyCodeView(isEmail: true, canSkip: false),
        ),
        _PageModel(
          title: 'Add your basic details',
          widget: BasicDetailsView(
            firstname: args.firstname,
            lastname: args.lastname,
          ),
        ),
      ],
      _PageModel(
        title: 'Add your phone number',
        widget: PhoneDetailsView(args.phone),
      ),
      _PageModel(
        title: 'Verify your phone number',
        widget: VerifyCodeView(
          isEmail: false,
          // Do not allow skipping verification
          canSkip: false,
          shouldRegister: args.role.isCurrentUserCustomer,
        ),
      ),

      /// Show only for vendor
      if (args.role.isVendor)
        _PageModel(
          title: 'Add your profile photo',
          widget: ProfileImageView(args.profilePhoto),
        ),
      if (args.role.isVendor) ...[
        const _PageModel(
          title: 'Add your business details',
          widget: FormFieldsPage(),
        ),
        const _PageModel(
          title: 'Add your bank details',
          widget: BankDetailsFormField(),
        ),
      ]
    ];

    return PopScope(
      canPop: state.index == 0,
      onPopInvokedWithResult: notifier.onPopInvokedWithResult,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Column(
            spacing: 4.0.w,
            children: <Widget>[
              FittedBox(
                child: Text(
                  '${children[state.index].title} '
                  '${state.index + 1}/${children.length}',
                ),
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
        body: children[state.index].widget,
      ),
    );
  }
}

class _PageModel {
  const _PageModel({
    required this.title,
    required this.widget,
  });

  final String title;
  final Widget widget;
}
