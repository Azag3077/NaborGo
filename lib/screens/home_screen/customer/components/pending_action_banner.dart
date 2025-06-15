import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../components/buttons.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../constants/text_style_constants.dart';

class PendingActionBanner extends StatelessWidget {
  final OrderPendingAction order;
  final VoidCallback onViewOrder;

  const PendingActionBanner({
    Key? key,
    required this.order,
    required this.onViewOrder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 12.0.h),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0.r),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade300,
                blurRadius: 8,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              )
            ],
          ),
          padding: EdgeInsets.all(16.0.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline_sharp, color: Colors.green, size: 32.w),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Accepted', style: Work4MeTextStyle.body2SemiBold),
                    SizedBox(height: 6.h),
                    const Text('Your order has been accepted.'),
                    SizedBox(height: 16.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 150.w),
                        child: CustomFilledButton(
                          text: 'View Order',
                          onPressed: onViewOrder,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
