import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/num.dart';
import '../../../../data/models/statistics.dart';

class MyEarningsView extends StatelessWidget {
  const MyEarningsView({
    super.key,
    required this.earnings,
    required this.onThisYear,
    required this.onThisMonth,
    required this.onThisWeek,
  });

  final StatisticsEarnings earnings;
  final VoidCallback onThisYear;
  final VoidCallback onThisMonth;
  final VoidCallback onThisWeek;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'My Earnings',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18.0.spMin,
          ),
        ),
        4.0.verticalSpace,
        Row(
          spacing: 10.0.w,
          children: <Widget>[
            _MyEarningsCard(
              label: 'This year',
              price: earnings.yearly,
              onPressed: onThisYear,
            ),
            _MyEarningsCard(
              label: 'This month',
              price: earnings.monthly,
              onPressed: onThisMonth,
            ),
            _MyEarningsCard(
              label: 'This week',
              price: earnings.weekly,
              onPressed: onThisWeek,
            ),
          ],
        ),
      ],
    );
  }
}

class _MyEarningsCard extends StatelessWidget {
  const _MyEarningsCard({
    required this.label,
    required this.price,
    required this.onPressed,
  });

  final String label;
  final num price;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MaterialButton(
        onPressed: onPressed,
        elevation: 0,
        highlightElevation: 0,
        padding: EdgeInsets.symmetric(vertical: 16.0.h),
        color: Colors.grey.shade200.withValues(alpha: .8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center, // Center horizontally
            mainAxisAlignment: MainAxisAlignment.center,   // Center vertically
            children: <Widget>[
              // Earnings label (e.g. "This year")
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.0.spMin,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4.0.h), // spacing between label and value
              // Earnings value (show dash if 0)
              Text(
                price == 0 ? '—' : price.toPrice(),
                style: TextStyle(
                  fontSize: 18.0.spMin,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
