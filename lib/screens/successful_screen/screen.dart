import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';

class SuccessfulScreen extends StatelessWidget {
  const SuccessfulScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Padding(
          padding: EdgeInsets.all(20.sp),
          child: Column(
            children: <Widget>[
              const Spacer(),
              Image.asset(
                Work4MeAssetsPath.successGif,
                width: 300.0.w,
                height: 300.0.h,
                fit: BoxFit.cover,
              ),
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
                onPressed: () =>
                    pushReplacementNamed(context, AppRoutes.login.routeName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
