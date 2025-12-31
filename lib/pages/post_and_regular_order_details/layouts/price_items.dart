import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';

class PriceItemsLayout extends StatelessWidget {
  const PriceItemsLayout({
    super.key,
    required this.priceItems,
  });

  final List<Map<String, dynamic>>? priceItems;

  @override
  Widget build(BuildContext context) {
    if (priceItems == null || priceItems!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(bottom: 12.0.h, left: 2.0.w),
          child: Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 18.0.sp,
                color: epicBlue,
              ),
              8.0.horizontalSpace,
              Text(
                'Selected Package',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15.0.spMin,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.only(bottom: 8.0.h),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12.0.r),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              // Header row
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 14.0.w, vertical: 10.0.h),
                decoration: BoxDecoration(
                  color: epicBlue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.0.r),
                    topRight: Radius.circular(12.0.r),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Service',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.0.spMin,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Qty',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.0.spMin,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Total',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.0.spMin,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Price items list
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: priceItems!.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: Colors.grey.shade200,
                  indent: 14.0.w,
                  endIndent: 14.0.w,
                ),
                itemBuilder: (context, index) {
                  final item = priceItems![index];
                  final name = item['name'] as String? ?? '';
                  final quantity = item['quantity'] as int? ?? 0;
                  final amount = item['amount'] as num? ?? 0;
                  final total = item['total'] as num? ?? (amount * quantity);
                  final isNegotiable = item['isNegotiable'] as bool? ?? false;

                  return Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 14.0.w, vertical: 12.0.h),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  fontSize: 13.0.spMin,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              if (isNegotiable) ...[
                                4.0.verticalSpace,
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.0.w,
                                    vertical: 2.0.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4.0.r),
                                    border: Border.all(
                                      color:
                                          Colors.green.withValues(alpha: 0.3),
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Text(
                                    'Negotiated',
                                    style: TextStyle(
                                      fontSize: 10.0.spMin,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            'x$quantity',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.0.spMin,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            total.toPrice(),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 14.0.spMin,
                              fontWeight: FontWeight.w700,
                              color: epicBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}
