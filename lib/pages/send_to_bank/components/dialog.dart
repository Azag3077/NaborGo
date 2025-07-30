import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../constants/asset_path.dart';
import '../../../core/extensions/num.dart';
import '../../../routers/router.dart';

class WithdrawalConfirmationSheet extends StatelessWidget {
  const WithdrawalConfirmationSheet({
    super.key,
    required this.amount,
    required this.fee,
  });

  final num amount;
  final num fee;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 32.0.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Confirmation',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 32.0.spMin,
              ),
            ),
            18.0.verticalSpace,
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Recipient bank',
                style:
                    TextStyle(fontWeight: FontWeight.w600, fontSize: 16.spMin),
              ),
            ),
            8.0.verticalSpace,
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                Image.asset(
                  Work4MeAssetsPath.bank,
                  width: 36.0.w,
                  height: 36.0.w,
                  fit: BoxFit.cover,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Johnny Nitro',
                        style: TextStyle(
                          fontSize: 14.0.spMin,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '0123456789',
                        style: TextStyle(
                          fontSize: 12.0.spMin,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            4.0.verticalSpace,
            const Divider(),
            4.0.verticalSpace,
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Transfer details',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.spMin,
                ),
              ),
            ),
            _Row(
              label: 'Transfer amount',
              value: amount,
            ),
            _Row(
              label: 'Transaction fee',
              value: fee,
            ),
            _Row(
              label: 'Total',
              value: amount + fee,
              isTotal: true,
            ),
            const Divider(),
            32.0.verticalSpace,
            Text(
              'Payment is instant',
              style: TextStyle(
                fontSize: 12.0.spMin,
                color: const Color(0xFF504D52),
              ),
            ),
            12.0.verticalSpace,
            AppButton.filled(
              text: 'Send Money',
              onPressed: () => pop(context, true),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final num value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 16.0.spMin,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w400,
          ),
        ),
        Text(
          value.toPrice(dp: 2),
          style: TextStyle(
            fontSize: 16.0.spMin,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
