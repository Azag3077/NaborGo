import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../routers/app_routes.dart';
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
    return SafeArea(
      child: BlurryBackground(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 32.0.h),
          child: Column(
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
                  fontWeight: FontWeight.normal,
                  color: Colors.black.withValues(alpha: .65),
                ),
              ),
              Row(
                spacing: 15.0.w,
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => pop(context, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: epicBlue,
                        side: BorderSide(color: btnOutlineColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0.r),
                        ),
                      ),
                      child: Center(child: Text(secBtnText)),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => pop(context, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: isError ? secRed : tileColor,
                        foregroundColor: isError ? pryRed : epicBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0.r),
                        ),
                      ),
                      child: Center(child: Text(pryBtnText)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
