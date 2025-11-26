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
        Row(
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              size: 22.sp,
              color: const Color(0xFF111827),
            ),
            SizedBox(width: 8.w),
            Text(
              'My Earnings',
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
            _MyEarningsCard(
              label: 'This Year',
              period: 'Year',
              price: earnings.yearly,
              onPressed: onThisYear,
            ),
            _MyEarningsCard(
              label: 'This Month',
              period: 'Month',
              price: earnings.monthly,
              onPressed: onThisMonth,
            ),
            _MyEarningsCard(
              label: 'This Week',
              period: 'Week',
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
    required this.period,
    required this.price,
    required this.onPressed,
  });

  final String label;
  final String period;
  final num price;
  final VoidCallback onPressed;

  Color get primaryColor {
    switch (period) {
      case 'Year':
        return const Color(0xFF8B5CF6);
      case 'Month':
        return const Color(0xFFEC4899);
      case 'Week':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF8B5CF6);
    }
  }

  Color get secondaryColor {
    switch (period) {
      case 'Year':
        return const Color(0xFF7C3AED);
      case 'Month':
        return const Color(0xFFDB2777);
      case 'Week':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF7C3AED);
    }
  }

  IconData get icon {
    switch (period) {
      case 'Year':
        return Icons.calendar_today_rounded;
      case 'Month':
        return Icons.date_range_rounded;
      case 'Week':
        return Icons.today_rounded;
      default:
        return Icons.calendar_today_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20.0.r),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  primaryColor.withValues(alpha: 0.12),
                  secondaryColor.withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.0.r),
              border: Border.all(
                color: primaryColor.withValues(alpha: 0.25),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 24.sp,
                  color: secondaryColor,
                ),
                SizedBox(height: 10.0.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    price == 0 ? "—" : price.toPrice(),
                    style: TextStyle(
                      fontSize: 17.0.spMin,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF111827),
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 6.0.h),
                Text(
                  period,
                  style: TextStyle(
                    fontSize: 11.0.spMin,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF4B5563),
                    letterSpacing: 0.3,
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
