import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/spinner.dart';
import '../../../components/dialog.dart';
import '../../../constants/text_constants.dart';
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
      child: ConfirmActionBottomSheetContent(
        title: 'Log out',
        subtitle: 'Are you sure you want to log out?',
        isError: true,
        pryBtnText: 'Log out',
        secBtnText: Work4MeText.cancel,
      ),
    );
  }
}
