import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/models/statistics.dart';

class MyOrdersView extends StatelessWidget {
  const MyOrdersView({
    super.key,
    required this.counts,
    required this.onCompleted,
    required this.onOngoing,
    required this.onPending,
  });

  final StatisticsCount counts;
  final VoidCallback onCompleted;
  final VoidCallback onOngoing;
  final VoidCallback onPending;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'My Orders',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18.0.spMin,
          ),
        ),
        4.0.verticalSpace,
        Row(
          spacing: 10.0.w,
          children: <Widget>[
            _MyOrderCard(
              label: 'Completed',
              value: counts.completed,
              bgColor: const Color(0xFFBFE4C2),
              fgColor: const Color(0xFF2C473D),
              onPressed: onCompleted,
            ),
            _MyOrderCard(
              label: 'Ongoing',
              value: counts.ongoing,
              bgColor: const Color(0xFFB6CEF8),
              fgColor: const Color(0xFF3A5FEF),
              onPressed: onOngoing,
            ),
            _MyOrderCard(
              label: 'Pending',
              value: counts.pending,
              bgColor: const Color(0xFFFDF5B9),
              fgColor: const Color(0xFF454748),
              onPressed: onPending,
            ),
          ],
        ),
      ],
    );
  }
}

class _MyOrderCard extends StatelessWidget {
  const _MyOrderCard({
    required this.label,
    required this.value,
    required this.bgColor,
    required this.fgColor,
    required this.onPressed,
  });

  final String label;
  final int value;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MaterialButton(
        color: bgColor,
        onPressed: onPressed,
        elevation: 0,
        highlightElevation: 0,
        padding: EdgeInsets.symmetric(vertical: 16.0.h),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                color: fgColor,
                fontSize: 14.0.spMin,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$value',
              style: TextStyle(
                color: fgColor,
                fontSize: 20.0.spMin,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
