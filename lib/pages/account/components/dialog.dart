import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/spinner.dart';
import '../../../constants/text_constants.dart';
import '../../../routers/app_routes.dart';
import '../../unauthenticated/page.dart';

class GuestSignInDialog extends StatelessWidget {
  const GuestSignInDialog(this.action, {super.key});

  final String action;

  @override
  Widget build(BuildContext context) {
    return BlurryBackground(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.0.r)),
        ),
        child: UnAuthenticatedPage(action, shouldPop: true),
      ),
    );
  }
}

class LogoutBottomSheetContent extends StatelessWidget {
  const LogoutBottomSheetContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlurryBackground(
      child: AlertDialog(
        content: Column(
          spacing: 24.0.h,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Log Out',
              style: TextStyle(
                fontSize: 32.0.spMin,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0E0E0E),
              ),
            ),
            Text(
              'Are you sure you want to log out?',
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
                    text: Work4MeText.cancel,
                    foregroundColor: Colors.grey.shade600,
                  ),
                ),
                Expanded(
                  child: AppButton.filledError(
                    onPressed: () => pop(context, true),
                    text: 'Log out',
                    backgroundColor: const Color(0xFFEB423F),
                    foregroundColor: Colors.white,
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
