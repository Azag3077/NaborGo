import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../routers/app_routes.dart';
import 'app_buttons.dart';
import 'spinner.dart';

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
    return BlurryBackground(
      child: AlertDialog(
        content: Column(
          spacing: 24.0.h,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(icon),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.0.spMin,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0E0E0E),
              ),
            ),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.0.spMin,
                fontWeight: FontWeight.w500,
                color: Colors.black.withValues(alpha: .65),
              ),
            ),
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                Expanded(
                  child: AppButton.outlined(
                    onPressed: () => pop(context, false),
                    text: secBtnText,
                    foregroundColor: Colors.grey.shade600,
                  ),
                ),
                Expanded(
                  child: AppButton.filled(
                    onPressed: () => pop(context, true),
                    text: pryBtnText,

                    backgroundColor: isError ? const Color(0xFFEB423F) : null,
                    // foregroundColor: isError ? pryRed : epicBlue,
                    // backgroundColor: const Color(0xFFEB423F),
                    // foregroundColor: Colors.white,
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
