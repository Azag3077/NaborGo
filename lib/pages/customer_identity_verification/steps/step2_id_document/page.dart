import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/page_indicator.dart';
import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
import '../../../../data/models/documents.dart';
import '../../../../routers/app_routes.dart';
import '../step2_id_capture/page.dart';

final _selectedDocTypeProvider =
    StateProvider.autoDispose<DocumentType?>((_) => null);

class CustomerVerificationStep2IdDocumentPage extends ConsumerWidget {
  const CustomerVerificationStep2IdDocumentPage({super.key});

  static const routeName = 'customer-verification-step2-id-doc';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(_selectedDocTypeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const Text('Select your ID type 2/4'),
            PageIndicator(
              length: 4,
              currentIndex: 1,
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
            Text(
              'Select ID type',
              style: TextStyle(
                fontSize: 24.0.spMin,
                color: const Color(0xFF2B2B2B),
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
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
            ...DocumentType.values.map((type) {
              final isSelected = selectedType == type;
              return Padding(
                padding: EdgeInsets.only(bottom: 8.0.h),
                child: ListTile(
                  onTap: () =>
                      ref.read(_selectedDocTypeProvider.notifier).state = type,
                  leading: Image.asset(type.icon, width: 40.sp, height: 40.sp),
                  title: Text(
                    type.text,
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
            }),
            32.0.verticalSpace,
            AppButton.filled(
              text: 'Continue',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              mainAxisSize: MainAxisSize.max,
              onPressed: selectedType != null
                  ? () => pushNamed(
                        context,
                        CustomerVerificationStep2IdCapturePage.routeName,
                        arguments: selectedType,
                      )
                  : null,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}
