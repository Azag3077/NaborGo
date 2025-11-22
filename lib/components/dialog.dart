import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../routers/app_routes.dart';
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
    // Naborgo brand dialog with epicBlue primary action
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.0.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.spMin,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0E0E0E),
                height: 1.3,
              ),
            ),

            SizedBox(height: 8.h),

            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.spMin,
                color: Colors.black.withValues(alpha: 0.68),
                height: 1.4,
              ),
            ),

            SizedBox(height: 20.h),

            // Actions: stacked vertical layout for better visibility
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    gradient: isError
                        ? null
                        : LinearGradient(
                            colors: [const Color(0xFF066DD1), const Color(0xFF0B5AB8)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                    color: isError ? const Color(0xFFEB423F) : null,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: isError
                            ? const Color(0xFFEB423F).withValues(alpha: 0.25)
                            : const Color(0xFF066DD1).withValues(alpha: 0.25),
                        offset: Offset(0, 3.h),
                        blurRadius: 8.r,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => pop(context, true),
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        alignment: Alignment.center,
                        child: Text(
                          pryBtnText,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.spMin,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                TextButton(
                  onPressed: () => pop(context, false),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    secBtnText,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 15.spMin,
                      fontWeight: FontWeight.w500,
                    ),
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
