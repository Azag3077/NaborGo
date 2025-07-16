import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/models/statistics.dart';

class MyActivitiesView extends StatelessWidget {
  const MyActivitiesView({
    super.key,
    required this.activities,
  });

  final List<StatisticsActivity> activities;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Other vendors activities',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18.0.spMin,
          ),
        ),
        4.0.verticalSpace,
        const Text(''),
      ],
    );
  }
}
