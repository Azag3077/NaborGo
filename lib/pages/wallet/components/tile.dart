import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../core/extensions/num.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.uniqueReference,
    required this.amount,
    required this.isIncome,
    required this.onTap,
    this.date,
  });
  final String uniqueReference;
  final num amount;
  final bool isIncome;
  final VoidCallback onTap;
  final DateTime? date;

  String _formatDate() {
    if (date == null) return '';
    
    // Convert UTC to local time
    final localDate = date!.toLocal();
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final txnDate = DateTime(localDate.year, localDate.month, localDate.day);
    
    if (txnDate.isAtSameMomentAs(today)) {
      return 'Today • ${DateFormat('h:mm a').format(localDate)}';
    } else if (txnDate.isAtSameMomentAs(yesterday)) {
      return 'Yesterday • ${DateFormat('h:mm a').format(localDate)}';
    } else {
      return DateFormat('MMM d, yyyy').format(localDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _formatDate();
    final refId = uniqueReference.split('-').last;
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                // Icon with gradient background
                Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isIncome
                          ? [
                              const Color(0xFF10B981),
                              const Color(0xFF059669),
                            ]
                          : [
                              const Color(0xFFEF4444),
                              const Color(0xFFDC2626),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                            .withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                    color: Colors.white,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                // Transaction details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isIncome ? Icons.check_circle_rounded : Icons.info_rounded,
                            size: 14.sp,
                            color: isIncome ? const Color(0xFF059669) : const Color(0xFFDC2626),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              isIncome ? 'Payment received' : 'Payment sent',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.sp,
                                color: const Color(0xFF111827),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Ref: $refId',
                        style: TextStyle(
                          color: const Color(0xFF6B7280),
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        dateText,
                        style: TextStyle(
                          color: const Color(0xFF9CA3AF),
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                // Amount
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isIncome ? '+' : '-'} ${amount.toPrice()}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                        color: isIncome ? const Color(0xFF059669) : const Color(0xFFDC2626),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: (isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        isIncome ? 'Credit' : 'Debit',
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w700,
                          color: isIncome ? const Color(0xFF059669) : const Color(0xFFDC2626),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}