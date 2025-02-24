import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/enums.dart';
import '../../routers/app_routes.dart';

class SelectUserTypeScreen extends ConsumerWidget {
  const SelectUserTypeScreen({super.key});

  static final routeName = 'select-user-type';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(Work4MeText.selectCustomerType),
      ),
      body: Column(
        children: <Widget>[
          24.verticalSpace,
          UserTypeCard(
            title: Work4MeText.customer,
            subtitle: Work4MeText.customerSub,
            centerImage: ImageAssetNames.customer,
            leftImage: ImageAssetNames.customerLeft,
            rightImage: ImageAssetNames.customerRight,
            onPressed: () => _onSelect(ref, true),
          ),
          SizedBox(height: 30.0.h),
          // _buildTypeCard(
          //   title: Work4MeText.vendor,
          //   subtitle: Work4MeText.vendorSub,
          //   image: Work4MeAssetsPath.vendor,
          //   onPressed: () => _onSelect(ref, false),
          // ),
          const Spacer(),
          TextButton(
            onPressed: () => pushNamed(context, AppRoutes.login.routeName),
            child: Text.rich(
              TextSpan(
                text: Work4MeText.alreadyHaveAccount,
                style: Work4MeTextStyle.caption1Medium,
                children: <InlineSpan>[
                  TextSpan(
                    text: Work4MeText.signIn,
                    style: TextStyle(color: epicBlue),
                  ),
                ],
              ),
            ),
          ),
          24.verticalSpace,
        ],
      ),
    );
  }

  void _onSelect(WidgetRef ref, bool isCustomer) {
    final role = isCustomer ? Role.customer : Role.vendor;
    //pushNamed(ref.context, AppRoutes.registration.routeName, arguments: role);
    pushNamed(ref.context, AppRoutes.selectAuthMethod.routeName,
        arguments: role);
  }
}

class UserTypeCard extends StatelessWidget {
  const UserTypeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leftImage,
    required this.centerImage,
    required this.rightImage,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String leftImage;
  final String centerImage;
  final String rightImage;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned(
          left: 0,
          child: Transform.rotate(
            angle: pi / 180 * 4,
            child: Image.asset(leftImage),
          ),
        ),
        Positioned(
          right: 0,
          child: Transform.rotate(
            angle: -pi / 180 * 4,
            child: Image.asset(rightImage),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(24.0.sp),
          child: MaterialButton(
            onPressed: onPressed,
            color: Colors.white,
            padding: EdgeInsets.all(24.0.sp),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(40.0.r),
            ),
            child: Column(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.0.r),
                  child: Image.asset(centerImage),
                ),
                Text(
                  title,
                  style: Work4MeTextStyle.body2Medium,
                ),
                SizedBox(height: 4.0.h),
                Text(
                  subtitle,
                  style: Work4MeTextStyle.caption1Regular,
                ),
                24.0.verticalSpace,
                FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: epicBlue,
                    padding: EdgeInsets.symmetric(horizontal: 48.0.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0.r),
                    ),
                  ),
                  child: Text('Select'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
