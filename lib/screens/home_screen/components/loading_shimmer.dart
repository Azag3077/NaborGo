import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../customer/components/home_card.dart';

class CustomerHomeLoadingShimmer extends StatelessWidget {
  const CustomerHomeLoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          8.0.verticalSpace,
          const QuickRequestLoadingGrid(),
          ServiceLoadingListView(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          ),
        ],
      ),
    );
  }
}
