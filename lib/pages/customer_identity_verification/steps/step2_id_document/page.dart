import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step 2 of 4',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7280),
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Select your ID type',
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
                      '50%',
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
                Container(
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 0.50,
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
                onPressed: selectedType != null
                    ? () => pushNamed(
                          context,
                          CustomerVerificationStep2IdCapturePage.routeName,
                          arguments: selectedType,
                        )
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
                      'Continue',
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
}
