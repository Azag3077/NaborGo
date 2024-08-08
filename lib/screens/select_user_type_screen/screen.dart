import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/enums.dart';
import '../../utils/providers.dart';

class SelectUserTypeScreen extends ConsumerWidget {
  const SelectUserTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24.0.w,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Text(
          Work4MeText.selectCustomerType,
          style: Work4MeTextStyle.h6SemiBold,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20.0.w,
          vertical: 10.0.h,
        ),
        child: Column(
          children: <Widget>[
            _buildTypeCard(
              title: Work4MeText.customer,
              subtitle: Work4MeText.customerSub,
              image: Work4MeAssetsPath.customer,
              onPressed: () => _onSelect(ref, true),
            ),
            SizedBox(height: 30.0.h),
            _buildTypeCard(
              title: Work4MeText.vendor,
              subtitle: Work4MeText.vendorSub,
              image: Work4MeAssetsPath.vendor,
              onPressed: () => _onSelect(ref, false),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(Work4MeText.alreadyHaveAccount),
                CustomTextButton(
                  text: Work4MeText.signIn,
                  onPressed: () =>
                      pushNamed(context, AppRoutes.login.routeName),
                ),
              ],
            ),
          ],
        ),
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
      padding: EdgeInsets.zero,
      color: const Color(0XFFF2F2F7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Image.asset(image),
          Padding(
            padding: EdgeInsets.all(12.0.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Work4MeTextStyle.body2Medium,
                ),
                SizedBox(height: 4.0.h),
                Text(
                  subtitle,
                  style: Work4MeTextStyle.caption1Regular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onSelect(WidgetRef ref, bool isCustomer) {
    ref.read(userTypeStateProvider.notifier).state =
        isCustomer ? UserType.customer : UserType.vendor;

    pushNamed(
      ref.context,
      AppRoutes.verification.routeName,
    );
  }
}
