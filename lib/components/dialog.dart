import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../routers/app_routes.dart';
import 'app_buttons.dart';
// spinner removed (unused in this dialog)

class ConfirmActionBottomSheetContent extends StatelessWidget {
  const ConfirmActionBottomSheetContent({
    super.key,
    required this.title,
    required this.subtitle,
    this.pryBtnText = 'Yes',
    this.secBtnText = 'Cancel',
    this.isError = false,
  });
  // icon removed to keep dialogs minimal by default. Callers no longer pass
  // an asset; the dialog is text-focused and compact.
  final String title;
  final String subtitle;
  final String pryBtnText;
  final String secBtnText;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    // Naborgo minimal confirm dialog: reduced padding, smaller avatar
    // and compact actions so the dialog feels lightweight.
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 28.0.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Compact, text-first confirm dialog (no icon).

            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.spMin,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0E0E0E),
              ),
            ),

            SizedBox(height: 6.h),

            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.spMin,
                color: Colors.black.withValues(alpha: 0.66),
                height: 1.25,
              ),
            ),

            SizedBox(height: 12.h),

            // Actions: compact horizontal layout
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => pop(context, false),
                    child: Text(secBtnText, style: TextStyle(color: Colors.grey.shade700, fontSize: 13.spMin)),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      minimumSize: Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),

                SizedBox(width: 8.w),

                Expanded(
                  child: AppButton.filled(
                    text: pryBtnText,
                    onPressed: () => pop(context, true),
                    backgroundColor: isError ? const Color(0xFFEB423F) : null,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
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
