import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/routes.dart';
import '../../utils/buttons.dart';
import '../login_screen/screen.dart';

class SuccessfulScreen extends StatelessWidget {
  const SuccessfulScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          children: <Widget>[
            const Spacer(),
            Image.asset(Work4MeAssetsPath.success),
            const Spacer(),
            Text(
              Work4MeText.registrationSuccessful,
              style: Work4MeTextStyle.h6Medium,
            ),
            SizedBox(height: 6.h),
            Text(
              Work4MeText.registrationSuccessfulSub,
              style: Work4MeTextStyle.caption1Regular,
            ),
            SizedBox(height: 32.h),
            CustomFilledButton(
              text: Work4MeText.login,
              onPressed: () => pushTo(context, LoginScreen()),
            ),
          ],
        ),
      ),
    );
  }
}
