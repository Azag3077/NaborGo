import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/routes.dart';
import '../verification_screen/verification_screen.dart';

enum UserType { customer, vendor }

final userTypeProvider = StateProvider<UserType?>((ref) => null);

class SelectUserTypeScreen extends ConsumerWidget {
  const SelectUserTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 0,
        leading: const SizedBox.shrink(),
        title: Text(
          Work4MeText.selectCustomerType,
          style: Work4MeTextStyle.h6SemiBold,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20.0.sp,
          vertical: 10.0.sp,
        ),
        child: Column(
          children: <Widget>[
            _buildTypeCard(
              title: Work4MeText.customer,
              subtitle: Work4MeText.customerSub,
              image: Work4MeAssetsPath.customer,
              onPressed: () => _gotoNextPage(ref, UserType.customer),
            ),
            SizedBox(height: 30.0.h),
            _buildTypeCard(
              title: Work4MeText.vendor,
              subtitle: Work4MeText.vendorSub,
              image: Work4MeAssetsPath.vendor,
              onPressed: () => _gotoNextPage(ref, UserType.vendor),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(Work4MeText.alreadyHaveAccount),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    foregroundColor: epicBlue,
                  ),
                  child: const Text(Work4MeText.signIn),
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

  void _gotoNextPage(WidgetRef ref, UserType userType) {
    ref.read(userTypeProvider.notifier).state = userType;
    pushTo(ref.context, const VerificationScreen());
  }
}
