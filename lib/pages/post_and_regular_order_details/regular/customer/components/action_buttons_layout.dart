import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/animated_widgets.dart';
import '../../../../../components/buttons.dart';
import '../../../../../core/extensions/animation.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/customer_orders.dart';

class CustomerActionButtonsLayout extends StatelessWidget {
  const CustomerActionButtonsLayout({
    super.key,
    required this.details,
    required this.isLoading,
    required this.onMakePayment,
    required this.onWhereIsMyVendor,
    required this.onReviewOrder,
  });

  final bool isLoading;
  final OrderExtraDetails? details;
  final VoidCallback onMakePayment;
  final VoidCallback onWhereIsMyVendor;
  final VoidCallback onReviewOrder;

  @override
  Widget build(BuildContext context) {
    final details = this.details;
    final price = details?.price;

    if (details == null) return const SizedBox.shrink();

    String? text;
    Widget? icon;
    Widget? extra;
    VoidCallback? callback;

    switch (details.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Accepted:
      case RegularOrderStatus.$PendingStartConfirmation:
        break;

      case RegularOrderStatus.$Started:
        if (details.isVendorPossiblyAwol && details.dispute == null) {
          icon = const Icon(Icons.location_pin);
          text = 'Where is my vendor?';
          callback = onWhereIsMyVendor;
        }

      case RegularOrderStatus.$AwaitingPayment:
        // isLoading = price == null;
        text = price == null ? 'Pay' : 'Pay ${price.toPrice()} Now';
        callback = onMakePayment;
        extra = CustomAnimatedSwitcher(
          value: price != null,
          child: price == null
              ? const SizedBox.shrink()
              : Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 16.0.h,
                    horizontal: 16.0.w,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  child: Text(
                    'You are about to pay ${price.toPrice()} '
                    'to complete this request. '
                    'Please confirm payment to proceed',
                    style: TextStyle(
                      fontSize: 14.0.spMin,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
        )
            .animate()
            .fadeIn(delay: 500.ms, duration: 500.ms, curve: Curves.easeOut)
            .scaleXY(delay: 500.ms, curve: Curves.easeOut);

      case RegularOrderStatus.$Completed:
        if (!details.hasReviewed) {
          text = 'Review order';
          callback = onReviewOrder;
        }

      case RegularOrderStatus.$Rejected:
      case RegularOrderStatus.$Cancelled:
    }

    if (text == null) return const SizedBox.square();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 16.0.h,
          horizontal: 16.0.w,
        ),
        child: Column(
          spacing: 12.0.h,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (extra != null) extra,
            CustomFilledButton(
              isLoading: isLoading,
              icon: icon,
              text: text,
              onPressed: callback,
            ),
          ],
        ),
      ).animateBaseButton(),
    );
  }
}
