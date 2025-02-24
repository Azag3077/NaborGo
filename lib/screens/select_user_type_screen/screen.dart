import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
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
          _buildTypeCard(
            title: Work4MeText.customer,
            subtitle: Work4MeText.customerSub,
            image: Work4MeAssetsPath.customer,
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

  Widget _buildTypeCard({
    required String title,
    required String subtitle,
    required String image,
    required VoidCallback onPressed,
  }) {
    return MaterialButton(
      onPressed: onPressed,
      color: Colors.white,
      padding: EdgeInsets.all(24.0.sp),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0.r),
      ),
      child: Column(
        children: <Widget>[
          Image.asset(image),
          Text(
            title,
            style: Work4MeTextStyle.body2Medium,
          ),
          SizedBox(height: 4.0.h),
          Text(
            subtitle,
            style: Work4MeTextStyle.caption1Regular,
          ),
          FilledButton(
            onPressed: () {},
            child: Text('Select'),
          ),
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
