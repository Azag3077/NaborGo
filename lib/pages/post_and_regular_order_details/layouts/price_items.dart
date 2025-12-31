import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';
import '../components/title_text.dart';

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

    // Calculate grand total
    final grandTotal = priceItems!.fold<num>(
      0,
      (sum, item) => sum + ((item['total'] as num?) ?? 0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const TitleText('Package Details'),
        Container(
          margin: EdgeInsets.only(bottom: 8.0.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                epicBlue.withValues(alpha: 0.02),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(16.0.r),
            border: Border.all(color: Colors.grey.shade200, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade100,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Items list
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.all(14.0.w),
                itemCount: priceItems!.length,
                separatorBuilder: (context, index) => Column(
                  children: [
                    12.0.verticalSpace,
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: Colors.grey.shade200,
                    ),
                    12.0.verticalSpace,
                  ],
                ),
                itemBuilder: (context, index) {
                  final item = priceItems![index];
                  final name = item['name'] as String? ?? '';
                  final quantity = item['quantity'] as int? ?? 0;
                  final amount = item['amount'] as num? ?? 0;
                  final total = item['total'] as num? ?? (amount * quantity);
                  final isNegotiable = item['isNegotiable'] as bool? ?? false;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Service icon/number
                      Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              epicBlue.withValues(alpha: 0.15),
                              epicBlue.withValues(alpha: 0.08),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 14.spMin,
                              fontWeight: FontWeight.w700,
                              color: epicBlue,
                              fontFamily: Work4MeAssetsPath.work4MeFont,
                            ),
                          ),
                        ),
                      ),
                      12.0.horizontalSpace,
                      // Service details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 14.5.spMin,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F1F1F),
                                letterSpacing: -0.2,
                                height: 1.3,
                              ),
                            ),
                            6.0.verticalSpace,
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 3.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    '${amount.toPrice()} × $quantity',
                                    style: TextStyle(
                                      fontSize: 12.spMin,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                                if (isNegotiable) ...[
                                  6.0.horizontalSpace,
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          const Color(0xFF10B981),
                                          const Color(0xFF059669),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(6.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF10B981)
                                              .withOpacity(0.3),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified,
                                          size: 11.sp,
                                          color: Colors.white,
                                        ),
                                        4.0.horizontalSpace,
                                        Text(
                                          'Negotiated',
                                          style: TextStyle(
                                            fontSize: 10.5.spMin,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      8.0.horizontalSpace,
                      // Total price
                      Text(
                        total.toPrice(),
                        style: TextStyle(
                          fontSize: 16.spMin,
                          fontWeight: FontWeight.w800,
                          color: epicBlue,
                          fontFamily: Work4MeAssetsPath.work4MeFont,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  );
                },
              ),

              // Grand total footer
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      epicBlue.withValues(alpha: 0.08),
                      epicBlueSecondary.withValues(alpha: 0.06),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16.r),
                    bottomRight: Radius.circular(16.r),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: epicBlue.withValues(alpha: 0.15),
                      width: 1.5,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(6.sp),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                epicBlue.withValues(alpha: 0.2),
                                epicBlue.withValues(alpha: 0.12),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(
                            Icons.receipt_long,
                            size: 16.sp,
                            color: epicBlue,
                          ),
                        ),
                        10.0.horizontalSpace,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Package Cost',
                              style: TextStyle(
                                fontSize: 12.5.spMin,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                                letterSpacing: 0.1,
                              ),
                            ),
                            2.0.verticalSpace,
                            Text(
                              '${priceItems!.length} item${priceItems!.length > 1 ? 's' : ''}',
                              style: TextStyle(
                                fontSize: 11.spMin,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [epicBlue, const Color(0xFF0B5AB8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: epicBlue.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        grandTotal.toPrice(),
                        style: TextStyle(
                          fontSize: 17.spMin,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFamily: Work4MeAssetsPath.work4MeFont,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}
