import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/text.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../data/models/documents.dart';
import '../../components/page_indicator.dart';
import 'provider.dart';

class KycStep1DocTypeSelectionPage extends ConsumerWidget {
  const KycStep1DocTypeSelectionPage({super.key});

  static const routeName = 'kyc-step-1-doc-type-selection';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(kycStep1DocTypeSelectionPageProvider);
    final notifier = ref.read(kycStep1DocTypeSelectionPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const KycPageTitle(
          title: 'Select your ID type',
          currentStep: 1,
        ),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            24.0.verticalSpace,
            Text(
              'Select ID type',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.0.spMin,
                color: const Color(0xFF2B2B2B),
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
            12.0.verticalSpace,
            ChevronButton(
              label: 'Document Issuing Country/Region',
              hintText: 'Select document country/region',
              text: 'Nigeria',
              leading: Text(
                '🇳🇬',
                style: TextStyle(
                  fontSize: 20.0.spMin,
                  color: Colors.white,
                ),
              ),
            ),

            12.0.verticalSpace,
            Text(
              'What method would you prefer to use?',
              style: TextStyle(
                color: const Color(0xFF1D1D1D),
                fontWeight: FontWeight.w500,
                fontSize: 16.0.spMin,
              ),
            ),
            4.0.verticalSpace,

            ///
            ...DocumentType.values.map((docType) {
              return _ListTile(
                leadingImage: docType.icon,
                title: docType.text,
                isSelected: docType == choice,
                onTap: () => notifier.onSelectedDocType(docType),
              );
            }),

            ///
            32.0.verticalSpace,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.0.r),
                boxShadow: [
                  BoxShadow(
                    color: choice == null
                        ? Colors.transparent
                        : epicBlue.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: choice == null
                    ? null
                    : () => notifier.onContinue(context),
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
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

class _ListTile extends StatelessWidget {
  const _ListTile({
    required this.leadingImage,
    required this.isSelected,
    required this.title,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final String leadingImage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0.h),
      child: ListTile(
        onTap: onTap,
        leading: Image.asset(leadingImage),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16.0.spMin,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w500,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0.r),
          side: BorderSide(
            color: Colors.grey.shade300,
            width: 1.4.w,
          ),
        ),
        trailing: IgnorePointer(
          child: Radio(
            value: isSelected,
            groupValue: true,
            onChanged: (_) {},
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            activeColor: epicBlue,
            fillColor: WidgetStateColor.resolveWith((callback) {
              if (callback.contains(WidgetState.selected)) {
                return epicBlue;
              }
              return Colors.blueGrey.shade300;
            }),
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 8.0.w,
          vertical: 8.0.h,
        ),
      ),
    );
  }
}
