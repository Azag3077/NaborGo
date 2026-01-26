import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/animation.dart';
import '../../data/models/documents.dart';
import 'provider.dart';

class KycGetStartedPage extends ConsumerWidget {
  const KycGetStartedPage(this.document, {super.key});

  final Document? document;

  static const routeName = 'kyc-get-started';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycGetStartedPageProvider);

    final bool allUploaded = (document?.isIdDocUploaded == true) &&
        (document?.isPhotoFileUploaded == true) &&
        (document?.isBvnUploaded == true);

    final bool isPending = allUploaded && (document?.status.isCreated == true);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text('Identity Verification'),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 16.0.h),
        children: <Widget>[
          // Header Icon
          Center(
            child: Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                color: epicBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_user_rounded,
                size: 32.sp,
                color: epicBlue,
              ),
            ),
          ),
          16.0.verticalSpace,
          
          // Title
          Text(
            "Let's Verify Your Identity",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24.0.spMin,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          8.0.verticalSpace,
          
          // Subtitle
          Text(
            'Complete the following steps to ensure your account security and unlock all features',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF6B7280),
              fontSize: 14.0.spMin,
              height: 1.4,
            ),
          ),
          20.0.verticalSpace,
          
          // Progress Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ProgressDot(isCompleted: document?.isIdDocUploaded ?? false),
              _ProgressLine(isCompleted: document?.isIdDocUploaded ?? false),
              _ProgressDot(isCompleted: document?.isPhotoFileUploaded ?? false),
              _ProgressLine(isCompleted: document?.isPhotoFileUploaded ?? false),
              _ProgressDot(isCompleted: document?.isBvnUploaded ?? false),
            ],
          ),
          20.0.verticalSpace,
          
          // Verification Steps Cards
          _VerificationCard(
            leadingImage: ImageAssetNames.idCard,
            title: 'Government ID',
            subtitle: 'NIN, passport, or driver\'s license',
            isCompleted: document?.isIdDocUploaded,
            stepNumber: 1,
          ),
          12.0.verticalSpace,
          _VerificationCard(
            leadingImage: ImageAssetNames.faceId,
            title: 'Face Verification',
            subtitle: 'Take a selfie to match your ID',
            isCompleted: document?.isPhotoFileUploaded,
            stepNumber: 2,
          ),
          12.0.verticalSpace,
          _VerificationCard(
            leadingImage: ImageAssetNames.idCard,
            title: 'Bank Verification Number',
            subtitle: 'Verify your BVN for final confirmation',
            isCompleted: document?.isBvnUploaded,
            stepNumber: 3,
          ),
          24.0.verticalSpace,
          
          if (isPending)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.0.w),
              decoration: BoxDecoration(
                color: epicBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12.0.r),
                border: Border.all(color: epicBlue.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: epicBlue,
                    size: 24.sp,
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Text(
                      'Your documents are under review. You will be notified once the verification is complete.',
                      style: TextStyle(
                        fontSize: 14.0.spMin,
                        height: 1.5,
                        color: const Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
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
                onPressed: () => notifier.onContinue(context, document),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                      vertical: 16.0.h, horizontal: 24.0.w),
                  disabledForegroundColor: Colors.white,
                  backgroundColor: epicBlue,
                  disabledBackgroundColor: disabledButtonBgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ).animateBaseButton(),
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

// Progress Dot Widget
class _ProgressDot extends StatelessWidget {
  const _ProgressDot({required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12.w,
      height: 12.w,
      decoration: BoxDecoration(
        color: isCompleted ? epicBlue : Colors.grey.shade300,
        shape: BoxShape.circle,
        border: Border.all(
          color: isCompleted ? epicBlue : Colors.grey.shade400,
          width: 2.w,
        ),
      ),
    );
  }
}

// Progress Line Widget
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.w,
      height: 2.h,
      color: isCompleted ? epicBlue : Colors.grey.shade300,
    );
  }
}

// Verification Card Widget
class _VerificationCard extends StatelessWidget {
  const _VerificationCard({
    required this.leadingImage,
    required this.title,
    required this.subtitle,
    required this.stepNumber,
    this.isCompleted = false,
  });

  final String leadingImage;
  final String title;
  final String subtitle;
  final int stepNumber;
  final bool? isCompleted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isCompleted == true
            ? epicBlue.withOpacity(0.05)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isCompleted == true
              ? epicBlue.withOpacity(0.3)
              : Colors.grey.shade200,
          width: isCompleted == true ? 2.w : 1.w,
        ),
      ),
      child: Row(
        children: [
          // Step Number and Icon
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: isCompleted == true
                      ? epicBlue.withOpacity(0.15)
                      : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCompleted == true
                        ? epicBlue.withOpacity(0.3)
                        : Colors.grey.shade300,
                  ),
                ),
                child: isCompleted == true
                    ? Icon(
                        Icons.check_circle,
                        color: epicBlue,
                        size: 32.sp,
                      )
                    : Center(
                        child: Text(
                          '$stepNumber',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
              ),
            ],
          ),
          16.horizontalSpace,
          // Title and Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.0.spMin,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
                4.verticalSpace,
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13.0.spMin,
                    color: const Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
