import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/animation.dart';
import '../../data/models/documents.dart';
import '../../data/network/api_services/documents.dart';
import 'provider.dart';

final _documentProvider = FutureProvider.autoDispose<Document?>((ref) async {
  return await DocumentsService.getDocuments();
});

class CustomerIdentityVerificationPage extends ConsumerWidget {
  const CustomerIdentityVerificationPage({this.initialDocument, super.key});

  final Document? initialDocument;

  static const routeName = 'customer-identity-verification';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentAsync = ref.watch(_documentProvider);
    final notifier = ref.read(customerVerificationProvider);

    return documentAsync.when(
      loading: () => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 1,
          surfaceTintColor: Colors.transparent,
          title: const Text('Verify Your Identity'),
          shadowColor: Colors.black.withValues(alpha: .4),
        ),
        body: Center(
          child: CircularProgressIndicator(color: epicBlue),
        ),
      ),
      error: (error, stack) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 1,
          surfaceTintColor: Colors.transparent,
          title: const Text('Verify Your Identity'),
          shadowColor: Colors.black.withValues(alpha: .4),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48.sp, color: Colors.red),
              16.0.verticalSpace,
              Text('Failed to load verification status'),
              16.0.verticalSpace,
              FilledButton(
                onPressed: () => ref.refresh(_documentProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (document) => _buildContent(context, ref, notifier, document),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    dynamic notifier,
    Document? document,
  ) {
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
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w, vertical: 20.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
          // Compact Header
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      epicBlue.withOpacity(0.1),
                      epicBlue.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.verified_user_rounded,
                  color: epicBlue,
                  size: 32.sp,
                ),
              ),
              16.0.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Identity Verification',
                      style: TextStyle(
                        fontSize: 20.0.sp,
                        color: const Color(0xFF2B2B2B),
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    4.0.verticalSpace,
                    Text(
                      'Complete 4 quick steps to start helping',
                      style: TextStyle(
                        fontSize: 13.0.sp,
                        color: const Color(0xFF6B7280),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          16.0.verticalSpace,
          
          // Info message
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.0.w, vertical: 12.0.h),
            decoration: BoxDecoration(
              color: epicBlue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8.0.r),
              border: Border.all(
                color: epicBlue.withOpacity(0.15),
              ),
            ),
            child: Text(
              'We need to verify your identity to keep the community safe and ensure your earnings reach you. Takes less than 2 minutes.',
              style: TextStyle(
                fontSize: 13.0.sp,
                color: const Color(0xFF374151),
                height: 1.4,
              ),
            ),
          ),
          16.0.verticalSpace,

          // Verification steps checklist
          _ListTile(
            leadingImage: Work4MeSvgAssets.bank,
            title: 'Bank Account',
            subtitle: 'Where you\'ll receive payments',
            isCompleted: document?.isBankUpdated,
          ),
          _ListTile(
            leadingImage: Work4MeSvgAssets.document,
            title: 'Government ID',
            subtitle: 'NIN, passport, or driver\'s license',
            isCompleted: document?.isIdDocUploaded,
          ),
          _ListTile(
            leadingImage: ImageAssetNames.faceId,
            title: 'Face Photo',
            subtitle: 'Quick selfie verification',
            isCompleted: document?.isPhotoFileUploaded,
          ),
          _ListTile(
            leadingImage: ImageAssetNames.idCard,
            title: 'BVN',
            subtitle: 'Bank Verification Number',
            isCompleted: document?.isBvnUploaded,
          ),
          24.0.verticalSpace,

          if (isPending)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.0.w, vertical: 12.0.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9E6),
                borderRadius: BorderRadius.circular(8.0.r),
                border: Border.all(
                  color: const Color(0xFFFFE499),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 20.sp,
                  ),
                  10.0.horizontalSpace,
                  Expanded(
                    child: Text(
                      'Under review. We\'ll notify you soon.',
                      style: TextStyle(
                        fontSize: 13.0.sp,
                        color: const Color(0xFF92400E),
                        height: 1.3,
                        fontWeight: FontWeight.w500,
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
                  padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 24.0.w),
                  backgroundColor: epicBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.0.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      'Start Verification',
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 8.0.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20.0.sp,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ).animateBaseButton(),
          ],
        ),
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
    return Container(
      margin: EdgeInsets.only(bottom: 10.0.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0.r),
        border: Border.all(
          color: isCompleted == true 
              ? epicBlue.withOpacity(0.3)
              : Colors.grey.shade200,
          width: 1.5,
        ),
      ),
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14.0.w,
          vertical: 8.0.h,
        ),
        leading: Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(
            color: isCompleted == true
                ? epicBlue.withOpacity(0.1)
                : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              leadingImage.endsWith('.svg')
                  ? SvgPicture.asset(
                      leadingImage,
                      width: 20.sp,
                      height: 20.sp,
                      colorFilter: ColorFilter.mode(
                        isCompleted == true ? epicBlue : Colors.grey.shade600,
                        BlendMode.srcIn,
                      ),
                    )
                  : Image.asset(
                      leadingImage,
                      width: 20.sp,
                      height: 20.sp,
                      color: isCompleted == true ? epicBlue : Colors.grey.shade600,
                    ),
              if (isCompleted == true)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Icon(
                    Icons.check_circle,
                    color: epicBlue,
                    size: 16.sp,
                  ),
                ),
            ],
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15.0.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
            letterSpacing: -0.2,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12.0.sp,
            color: const Color(0xFF6B7280),
            height: 1.3,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: Colors.grey.shade400,
          size: 20.sp,
        ),
      ),
    );
  }
}
