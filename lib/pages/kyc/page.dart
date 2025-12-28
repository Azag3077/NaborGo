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
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('KYC'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.0.w),
        children: <Widget>[
          8.0.verticalSpace,
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Let's get started",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.0.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          4.0.verticalSpace,
          Text(
            'To ensure the security of your account and '
            'protect against fraud, we require you to '
            'complete our identity verification process',
            style: TextStyle(
              color: const Color(0xFF8D8A90),
              fontSize: 14.0.spMin,
              height: 1.6,
            ),
          ),
          24.0.verticalSpace,
          _ListTile(
            leadingImage: ImageAssetNames.idCard,
            title: 'Photo ID',
            subtitle: 'NIN, passport, driver’s license supported.',
            isCompleted: document?.isIdDocUploaded,
          ),
          _ListTile(
            leadingImage: ImageAssetNames.faceId,
            title: 'Face ID',
            subtitle: 'Confirm that the portrait matches the '
                'picture on the identification document.',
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
              padding: EdgeInsets.symmetric(vertical: 12.0.h, horizontal: 12.0.w),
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
                child: Image.asset(leadingImage),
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
              // fontSize: 12.0.spMin,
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
