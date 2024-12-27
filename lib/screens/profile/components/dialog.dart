import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/buttons.dart';
import '../../../routers/app_routes.dart';

class GuestSigninDialog extends StatelessWidget {
  const GuestSigninDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Acton required'),
      content: const Text(
        'You have to be signed-in before you can make any request',
      ),
      actions: <Widget>[
        CustomFilledButton(
          text: 'Yes, Sign me up now',
          onPressed: () =>
              popUntil(context, AppRoutes.selectUserType.routeName),
        ),
        SizedBox(height: 12.0.h),
        CustomOutlinedButton(
          text: "No, I'll do this later",
          onPressed: () => pop(context),
        ),
      ],
    );
  }
}
