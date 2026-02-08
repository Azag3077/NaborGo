import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/animated_widgets.dart';
import '../../../../../components/buttons.dart';
import '../../../../../core/extensions/animation.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/orders.dart';

class CustomerActionButtonsLayout extends StatelessWidget {
  const CustomerActionButtonsLayout({
    super.key,
    required this.details,
    required this.isLoading,
    required this.onMakePayment,
    required this.onWhereIsMyVendor,
    this.onProposeCounterOffer,
    this.onAcceptOffer,
    this.onRenegotiatePrice,
    this.onPayMaterialCost,
  });

  final bool isLoading;
  final CustomerOrderDetails? details;
  final VoidCallback onMakePayment;
  final VoidCallback onWhereIsMyVendor;
  final VoidCallback? onProposeCounterOffer;
  final VoidCallback? onAcceptOffer;
  final VoidCallback? onRenegotiatePrice;
  final VoidCallback? onPayMaterialCost;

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
      case RegularOrderStatus.$Accepted:
      case RegularOrderStatus.$PendingStartConfirmation:
        break;

      case RegularOrderStatus.$Created:
        // Show negotiation buttons if price items exist, not yet agreed, and not finalized
        if (details.priceItems != null &&
            details.priceItems!.isNotEmpty &&
            !details.priceAgreed &&
            !(details.negotiationFinalized ?? false)) {
          // Only show buttons if vendor proposed (priceLastProposedByCurrentUser is false)
          // If customer proposed (priceLastProposedByCurrentUser is true), wait for vendor
          if (!details.priceLastProposedByCurrentUser) {
            // Vendor proposed, customer can counter or accept
            text = 'Accept Offer';
            callback = onAcceptOffer;
            extra = TextButton(
              onPressed: onProposeCounterOffer,
              child: Text(
                'Negotiate Price',
                style: TextStyle(fontSize: 15.sp),
              ),
            );
          }
          // else: Customer proposed, show no buttons (waiting for vendor)
        }
        // Set price negotiation (no price items) - show buttons if not finalized
        else if (details.priceItems == null || details.priceItems!.isEmpty) {
          if (details.price != null && !details.priceAgreed && !details.priceLastProposedByCurrentUser) {
            // Vendor proposed a price, customer can accept or counter
            text = 'Accept Price';
            callback = onAcceptOffer;
            // Only show negotiate option if not finalized
            if (!(details.negotiationFinalized ?? false)) {
              extra = TextButton(
                onPressed: onRenegotiatePrice,
                child: Text(
                  'Negotiate Price',
                  style: TextStyle(fontSize: 15.sp),
                ),
              );
            }
          }
        }
        break;

      case RegularOrderStatus.$Started:
        // Show material cost payment button if vendor has requested and not yet disbursed
        if (details.materialCostRequestedAmount != null &&
            details.materialCostRequestedAmount! > 0 &&
            (details.materialCostDisbursedAmount == null ||
                details.materialCostDisbursedAmount == 0)) {
          print('🔴 Setting Pay Material Cost button');
          print('🔴 onPayMaterialCost is null: ${onPayMaterialCost == null}');
          text = 'Pay Material Cost ${details.materialCostRequestedAmount!.toPrice()}';
          callback = onPayMaterialCost;
          icon = const Icon(Icons.build_circle);
        } else if (details.isVendorPossiblyAwol && details.dispute == null) {
          icon = const Icon(Icons.location_pin);
          text = 'Where is my vendor?';
          callback = onWhereIsMyVendor;
        }

      case RegularOrderStatus.$AwaitingPayment:
        // Calculate remaining balance after material cost disbursement
        final remainingBalance = (price ?? 0) - (details.materialCostDisbursedAmount ?? 0);
        text = remainingBalance <= 0
            ? 'Pay'
            : 'Pay ${remainingBalance.toPrice()} Now';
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.payment_rounded,
                            size: 20.sp,
                            color: const Color(0xFF066DD1),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Payment Required',
                            style: TextStyle(
                              fontSize: 15.0.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      if (details.materialCostDisbursedAmount != null &&
                          details.materialCostDisbursedAmount! > 0) ...[
                        Text(
                          'Total: ${price.toPrice()}',
                          style: TextStyle(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Material Cost Paid: ${details.materialCostDisbursedAmount!.toPrice()}',
                          style: TextStyle(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Remaining: ${remainingBalance.toPrice()}',
                          style: TextStyle(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF066DD1),
                          ),
                        ),
                      ] else
                        Text(
                          'Amount: ${price.toPrice()}',
                          style: TextStyle(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF066DD1),
                          ),
                        ),
                      SizedBox(height: 6.h),
                      Text(
                        'Confirm payment to complete this order and support your vendor.',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7280),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
        )
            .animate()
            .fadeIn(delay: 500.ms, duration: 500.ms, curve: Curves.easeOut)
            .scaleXY(delay: 500.ms, curve: Curves.easeOut);

      case RegularOrderStatus.$Completed:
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
