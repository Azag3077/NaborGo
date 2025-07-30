import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/num.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.name,
    required this.subText,
    required this.amount,
    required this.isIncome,
    required this.onTap,
  });
  final String name;
  final String subText;
  final num amount;
  final bool isIncome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 24.r,
        backgroundColor:
            isIncome ? const Color(0xFFEFFAEF) : const Color(0xFFFFF0F0),
        child: Icon(
          isIncome ? Icons.arrow_downward : Icons.arrow_upward,
          color: isIncome ? const Color(0xFF34B233) : const Color(0xFFEE5D5D),
        ),
      ),
      title: Text(
        name,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subText,
        style: TextStyle(
          color: Colors.grey,
          fontSize: 12.sp,
        ),
      ),
      trailing: Text(
        amount.toPrice(),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14.sp,
          color: isIncome ? Colors.black : Colors.red,
        ),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16.0.w,
      ),
    );
  }
}
