import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/page_indicator.dart';
import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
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
          spacing: 4.0.w,
          children: <Widget>[
            const Text('Enter your BVN 4/4'),
            PageIndicator(
              length: 4,
              currentIndex: 3,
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
          32.0.verticalSpace,
          AppButton.filled(
            text: 'Submit Verification',
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            mainAxisSize: MainAxisSize.max,
            onPressed: bvn.length == 11
                ? () => _onContinue(context, ref, bvn)
                : null,
          ),
            12.0.verticalSpace,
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
