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
        Row(
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 22.sp,
              color: const Color(0xFF111827),
            ),
            SizedBox(width: 8.w),
            Text(
              'My Orders',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 19.0.spMin,
                color: const Color(0xFF111827),
              ),
            ),
          ],
        ),
        12.0.verticalSpace,
        Row(
          spacing: 12.0.w,
          children: <Widget>[
            _MyOrderCard(
              label: 'Completed',
              value: counts.completed,
              icon: Icons.check_circle_rounded,
              gradientColors: [
                const Color(0xFF10B981),
                const Color(0xFF059669),
              ],
              onPressed: onCompleted,
            ),
            _MyOrderCard(
              label: 'Ongoing',
              value: counts.ongoing,
              icon: Icons.schedule_rounded,
              gradientColors: [
                const Color(0xFF3B82F6),
                const Color(0xFF2563EB),
              ],
              onPressed: onOngoing,
            ),
            _MyOrderCard(
              label: 'Pending',
              value: counts.pending,
              icon: Icons.hourglass_empty_rounded,
              gradientColors: [
                const Color(0xFFF59E0B),
                const Color(0xFFD97706),
              ],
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
    required this.icon,
    required this.gradientColors,
    required this.onPressed,
  });

  final String label;
  final int value;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16.0.r),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors.map((c) => c.withValues(alpha: 0.12)).toList(),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16.0.r),
              border: Border.all(
                color: gradientColors.first.withValues(alpha: 0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors.first.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(vertical: 18.0.h, horizontal: 8.w),
            child: Column(
              children: <Widget>[
                Icon(
                  icon,
                  color: gradientColors.last,
                  size: 24.sp,
                ),
                SizedBox(height: 8.h),
                Text(
                  '$value',
                  style: TextStyle(
                    color: gradientColors.last,
                    fontSize: 24.0.spMin,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  label,
                  style: TextStyle(
                    color: gradientColors.last.withValues(alpha: 0.85),
                    fontSize: 13.0.spMin,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
