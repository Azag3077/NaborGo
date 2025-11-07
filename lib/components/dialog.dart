import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../routers/app_routes.dart';
import 'app_buttons.dart';
// spinner removed (unused in this dialog)

class ConfirmActionBottomSheetContent extends StatelessWidget {
  const ConfirmActionBottomSheetContent({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.pryBtnText = 'Yes',
    this.secBtnText = 'Cancel',
    this.isError = false,
  });

  final String icon;
  final String title;
  final String subtitle;
  final String pryBtnText;
  final String secBtnText;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    // Naborgo-styled confirm dialog: compact card with rounded avatar,
    // clear title, supporting text and two actions (secondary text + primary).
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.0.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon avatar
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Center(child: Image.asset(icon, width: 36.w, height: 36.w)),
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.spMin,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0E0E0E),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.spMin,
                color: Colors.black.withOpacity(0.68),
              ),
            ),
            SizedBox(height: 18.h),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => pop(context, false),
                    child: Text(secBtnText, style: TextStyle(color: Colors.grey.shade700)),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: AppButton.filled(
                    text: pryBtnText,
                    onPressed: () => pop(context, true),
                    backgroundColor: isError ? const Color(0xFFEB423F) : null,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
