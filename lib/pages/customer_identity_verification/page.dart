import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../components/app_buttons.dart';
import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/models/documents.dart';
import 'provider.dart';

class CustomerIdentityVerificationPage extends ConsumerWidget {
  const CustomerIdentityVerificationPage(this.document, {super.key});

  final Document? document;

  static const routeName = 'customer-identity-verification';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(customerVerificationProvider);

    final bool allUploaded = (document?.isIdDocUploaded == true) &&
        (document?.isPhotoFileUploaded == true) &&
        (document?.isBvnUploaded == true);

    final bool isPending = allUploaded && (document?.status.isCreated == true);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('Verify Your Identity'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: ListView(
        padding: EdgeInsets.all(20.0.sp),
        children: <Widget>[
          // Header message
          Container(
            padding: EdgeInsets.all(16.0.sp),
            decoration: BoxDecoration(
              color: epicBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: epicBlue.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user,
                  color: epicBlue,
                  size: 32.sp,
                ),
                12.0.horizontalSpace,
                Expanded(
                  child: Text(
                    'To help neighbors and receive payments, we need to confirm your identity.\n\n'
                    'This keeps the community safe and ensures your earnings go directly to you.\n\n'
                    'Takes less than 2 minutes.',
                    style: TextStyle(
                      fontSize: 14.spMin,
                      color: Colors.grey.shade800,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          24.0.verticalSpace,

          // Verification steps checklist
          _ListTile(
            leadingImage: Work4MeSvgAssets.bank,
            title: 'Bank Account',
            subtitle: 'Where you\'ll receive your payments',
            isCompleted: false, // We'll check this separately in the step
          ),
          _ListTile(
            leadingImage: Work4MeSvgAssets.document,
            title: 'Photo ID',
            subtitle: 'NIN, passport, driver\'s license supported.',
            isCompleted: document?.isIdDocUploaded,
          ),
          _ListTile(
            leadingImage: ImageAssetNames.faceId,
            title: 'Face Photo',
            subtitle: 'Confirm your identity with a selfie.',
            isCompleted: document?.isPhotoFileUploaded,
          ),
          _ListTile(
            leadingImage: ImageAssetNames.idCard,
            title: 'BVN',
            subtitle: 'Verify your identity using your '
                'Bank Verification Number.',
            isCompleted: document?.isBvnUploaded,
          ),
          48.0.verticalSpace,

          if (isPending)
            Container(
              width: double.infinity,
              padding:
                  EdgeInsets.symmetric(vertical: 12.0.h, horizontal: 12.0.w),
              decoration: BoxDecoration(
                color: announcementBGColor,
                borderRadius: BorderRadius.circular(8.0.r),
              ),
              child: Text(
                'Your documents have been uploaded and are being reviewed. We will notify you when the review is complete.',
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  height: 1.4,
                ),
              ),
            )
          else
            AppButton.filled(
              text: 'Continue',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              onPressed: () => notifier.onContinue(context, document),
            ),
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

class _ListTile extends StatelessWidget {
  const _ListTile({
    required this.leadingImage,
    required this.title,
    required this.subtitle,
    this.isCompleted = false,
  });

  final String leadingImage;
  final String title;
  final String subtitle;
  final bool? isCompleted;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        ListTile(
          horizontalTitleGap: 8.0.w,
          leading: Stack(
            alignment: Alignment.bottomRight,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(
                  right: 10.0.w,
                  bottom: 7.0.w,
                ),
                child: leadingImage.endsWith('.svg')
                    ? SvgPicture.asset(leadingImage, width: 40.sp, height: 40.sp)
                    : Image.asset(leadingImage, width: 40.sp, height: 40.sp),
              ),
              if (isCompleted == true)
                Icon(
                  Icons.check_circle,
                  color: epicBlue,
                  size: 32.0.sp,
                ),
            ],
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16.0.spMin,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12.0.spMin,
              fontFamily: 'Roboto',
            ),
          ),
          contentPadding: EdgeInsets.only(right: 12.0.w),
        ),
        const Divider(height: 0),
      ],
    );
  }
}
