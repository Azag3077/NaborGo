import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../data/models/user.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/snack_bar.dart';

final _bvnStateProvider = StateProvider.autoDispose<String>((_) => '');

class CustomerVerificationStep4BvnPage extends ConsumerWidget {
  const CustomerVerificationStep4BvnPage({super.key});

  static const routeName = 'customer-verification-step4-bvn';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bvn = ref.watch(_bvnStateProvider);

    return Scaffold(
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
                        'Step 4 of 4',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7280),
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Enter your BVN',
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
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF066DD1),
                        Color(0xFF0B5AB8),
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
                      '100%',
                      style: TextStyle(
                        fontSize: 11.sp,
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
                Container(
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 1.0,
                  child: Container(
                    height: 8.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF066DD1),
                          Color(0xFF0B5AB8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(4.r),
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
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
          24.0.verticalSpace,
          CustomTextFormField(
            maxLength: 11,
            initialValue: bvn,
            label: 'Enter your 11 digit bvn',
            hintText: 'Enter your bvn',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) =>
                ref.read(_bvnStateProvider.notifier).state = value,
          ),
          48.0.verticalSpace,
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.0.r),
              boxShadow: [
                BoxShadow(
                  color: epicBlue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: bvn.length == 11
                  ? () => _onContinue(context, ref, bvn)
                  : null,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 24.0.w),
                disabledForegroundColor: Colors.white,
                backgroundColor: epicBlue,
                disabledBackgroundColor: disabledButtonBgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Text(
                    'Submit Verification',
                    style: TextStyle(
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(width: 8.0.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20.0.sp,
                  ),
                ],
              ),
            ),
          ).animateBaseButton(),
          18.0.verticalSpace,
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }

  Future<void> _onContinue(
    BuildContext context,
    WidgetRef ref,
    String bvn,
  ) async {
    showSpinnerDialog(context);

    final result = await DocumentsService.documentsBvn(bvn);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      showSnackBar(result.error!.message, SnackBarType.error);
      return;
    }

    // Update user profile to reflect verification status
    final userProfile = ref.read(userProfileProvider);
    if (userProfile != null) {
      ref.read(userProfileProvider.notifier).state = UserProfile(
        id: userProfile.id,
        firstName: userProfile.firstName,
        lastName: userProfile.lastName,
        email: userProfile.email,
        isGuest: userProfile.isGuest,
        phoneNumber: userProfile.phoneNumber,
        photoFileUri: userProfile.photoFileUri,
        createdOn: userProfile.createdOn,
        roleNames: userProfile.roleNames,
        isDocumentVerified: true,
      );
    }

    showSnackBar(
      'Identity verification submitted successfully! You can now offer help.',
      SnackBarType.success,
    );

    // Navigate back to home (pop all verification screens)
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
