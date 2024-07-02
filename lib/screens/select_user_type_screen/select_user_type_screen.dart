import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:work4me_mobile/constants/asset_path.dart';
import 'package:work4me_mobile/constants/color_constants.dart';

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
        title: const Text(
          'Select Customer type',
          style: TextStyle(
            fontSize: 24,
            fontFamily: Work4MeAssetsPath.work4MeFont,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20.0.h,
          vertical: 10.0.h,
        ),
        child: Column(
          children: <Widget>[
            _buildTypeCard(
              title: 'Customer',
              subtitle: 'I want to request for skilled personnels.',
              image: Work4MeAssetsPath.customer,
              onPressed: () => _gotoNextPage(ref, UserType.customer),
            ),
            SizedBox(height: 30.0.h),
            _buildTypeCard(
              title: 'Vendor (Service Provider)',
              subtitle: 'I want to offer my services.',
              image: Work4MeAssetsPath.vendor,
              onPressed: () => _gotoNextPage(ref, UserType.vendor),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text('I already have an account?'),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    foregroundColor: epicBlue,
                  ),
                  child: const Text('Sign In'),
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
        borderRadius: BorderRadius.circular(20.0.h),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Image.asset(image),
          Padding(
            padding: EdgeInsets.all(12.0.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.0.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade600,
                  ),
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
    Navigator.push(
      ref.context,
      MaterialPageRoute(builder: (context) => const VerificationScreen()),
    );
  }
}
