import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/dialog.dart';
import '../../data/enums.dart';
import '../../routers/router.dart';
import '../login/page.dart';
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
    this.isBecomeVendor = false,
    this.shouldShowBankDetailsStep = true,
    this.initialBankCode,
    this.initialBankAccountNumber,
    this.phone,
    this.email,
    this.token,
    this.firstname,
    this.lastname,
    this.profilePhoto,
  });

  final Role role;
  final AuthType authType;
  final bool isBecomeVendor;
  final bool shouldShowBankDetailsStep;
  final String? initialBankCode;
  final String? initialBankAccountNumber;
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
      ref
          .read(vendorRegistrationProvider.notifier)
          .initializeMode(isBecomeVendor: args.isBecomeVendor);
      ref.read(vendorRegistrationProvider.notifier).initializeBankDetails(
        bankCode: args.initialBankCode,
        accountNumber: args.initialBankAccountNumber,
          );
    });
  }

  Future<void> _onPopInvokedWithResult(
    bool didPop,
    dynamic notifier,
    BuildContext context,
  ) async {
    if (didPop) return;

    final state = ref.read(registrationPageProvider);
    final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;
    
    // Determine if we should show abandon dialog
    // Show it after verification screens and on forms where user is entering data
    final shouldShowAbandonDialog = _shouldShowAbandonDialog(state.index, args);
    
    if (shouldShowAbandonDialog) {
      // Show confirmation dialog for abandoning registration
      final shouldAbandon = await _showAbandonDialog();
      if (shouldAbandon == true && mounted) {
        // Navigate back to login screen - clear all routes and go to login
        pushNamedAndRemoveUntil(context, LoginScreen.routeName);
      }
    } else if (state.index == 0) {
      // Allow going back from the first screen (email entry)
      Navigator.of(context).pop();
    } else if (state.index > state.popIndex) {
      // Allow normal back navigation for other pages within the flow
      notifier.moveBack();
    }
    // For verification screens (at popIndex), do nothing (block back navigation)
  }

  bool _shouldShowAbandonDialog(int index, RegPageArgs args) {
    if (args.isBecomeVendor) {
      return index >= 2;
    }

    if (args.role.isVendor) {
      if (args.authType.isEmail) {
        // Email vendors: show abandon on early onboarding gates only.
        // Later vendor steps should allow stepping back (e.g. phone -> basic details).
        return index == 2 || index == 5;
      }

      // Social/phone vendors: show abandon only on first post-verification step.
      return index == 2;
    }

    if (args.authType.isEmail) {
      // For email customers, phone step should allow navigating back to basic details.
      return index == 2;
    }

    // Social/phone customers: keep existing behavior for post-verification.
    if (args.role.isCurrentUserCustomer && index >= 2) return true;

    return false;
  }

  Future<bool?> _showAbandonDialog() {
    return showDialog<bool?>(
      context: context,
      builder: (_) {
        return const ConfirmActionBottomSheetContent(
          title: 'Abandon Registration?',
          subtitle: 'Are you sure you want to abandon the registration process? You will need to start over.',
          isError: true,
          pryBtnText: 'Yes, abandon',
          secBtnText: 'Continue',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;

    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);
    final isBecomeVendorFlow = args.isBecomeVendor && args.role.isVendor;

    /// Keep it from disposing until this very page is popped off.
    ref.watch(vendorRegistrationProvider);

    // Check if we have valid names from social auth
    final hasFirstName = args.firstname != null && args.firstname!.trim().isNotEmpty;
    final hasLastName = args.lastname != null && args.lastname!.trim().isNotEmpty;
    final hasValidNames = hasFirstName && hasLastName;
    
    // Show name collection screen ONLY if:
    // 1. Email auth (always need to collect), OR
    // 2. Social auth but names are missing/empty
    final needsNameCollection =
        !isBecomeVendorFlow && (args.authType.isEmail || !hasValidNames);

    final children = <_PageModel>[
      if (!isBecomeVendorFlow && args.authType.isEmail) ...[
        _PageModel(
          title: 'Add your email',
          widget: EmailView(args.email, role: args.role),
        ),
        _PageModel(
          title: 'Verify your email',
          widget: VerifyCodeView(isEmail: true, canSkip: false, role: args.role),
        ),
      ],
      // Show basic details screen if email auth OR social auth without valid names
      if (needsNameCollection)
        _PageModel(
          title: 'Add your basic details',
          widget: BasicDetailsView(
            role: args.role,
            firstname: args.firstname,
            lastname: args.lastname,
          ),
        ),
      if (!isBecomeVendorFlow) ...[
        _PageModel(
          title: 'Add your phone number',
          widget: PhoneDetailsView(args.phone, role: args.role),
        ),
        _PageModel(
          title: 'Verify your phone number',
          widget: VerifyCodeView(
            isEmail: false,
            // Do not allow skipping verification
            canSkip: false,
            shouldRegister: args.role.isCurrentUserCustomer,
            role: args.role,
          ),
        ),
      ],

      /// Show only for vendor
      if (args.role.isVendor)
        _PageModel(
          title: 'Add your profile photo',
          widget: ProfileImageView(args.profilePhoto, role: args.role),
        ),
      if (args.role.isVendor) ...[
        _PageModel(
          title: 'Add your business details',
          widget: FormFieldsPage(
            isFinalStep: !args.shouldShowBankDetailsStep,
          ),
        ),
        if (args.shouldShowBankDetailsStep)
          const _PageModel(
            title: 'Add your bank details',
            widget: BankDetailsFormField(),
          ),
      ]
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _onPopInvokedWithResult(didPop, notifier, context),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${state.index + 1} of ${children.length}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6B7280),
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          children[state.index].title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 48.w,
                    height: 48.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF066DD1),
                          const Color(0xFF0B5AB8),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF066DD1).withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '${children.length > 1 ? (state.index / children.length * 100).round() : 0}%',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Stack(
                children: [
                  // Background track
                  Container(
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  // Progress bar with gradient
                  FractionallySizedBox(
                    widthFactor: children.length > 1 ? (state.index / children.length).clamp(0.0, 1.0) : 0,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      height: 8.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF066DD1),
                            Color(0xFF0EA5E9),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF066DD1).withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          toolbarHeight: 90.h,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(1.h),
            child: Container(
              height: 1.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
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
