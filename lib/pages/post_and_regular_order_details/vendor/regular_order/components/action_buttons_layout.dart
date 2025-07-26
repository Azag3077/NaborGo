import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/animated_widgets.dart';
import '../../../../../components/buttons.dart';
import '../../../../../core/extensions/animation.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/vendor_orders.dart';

class ActionButtonsLayout1 extends StatelessWidget {
  const ActionButtonsLayout1({
    super.key,
    required this.details,
    required this.onMakePayment,
    required this.onWhereIsMyVendor,
    required this.onReviewOrder,
  });

  final VendorOrderDetails? details;
  final VoidCallback onMakePayment;
  final VoidCallback onWhereIsMyVendor;
  final VoidCallback onReviewOrder;

  @override
  Widget build(BuildContext context) {
    if (details == null) return const SizedBox.shrink();

    final price = details!.price;

    String? text;
    Widget? icon;
    Widget? extra;
    bool isLoading = false;
    VoidCallback? callback;

    switch (details!.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Accepted:
      case RegularOrderStatus.$PendingStartConfirmation:
        break;
      case RegularOrderStatus.$Started:
        if (
            // details!.isVendorPossiblyAwol &&
            details!.dispute == null) {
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
        // if (!details!.hasReviewed) {
        text = 'Review order';
        callback = onReviewOrder;
      // }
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

class ActionButtonsLayout extends StatelessWidget {
  const ActionButtonsLayout({
    super.key,
    this.details,
    required this.isCurrentUserCustomer,
    required this.isLoading,
    this.onMakePayment,
    this.onMarkAsComplete,
    this.onMarkInProgress,
    this.onReviewOrder,
    this.onPostOffer,
  });

  final bool isLoading;
  final bool isCurrentUserCustomer;
  final VendorOrderDetails? details;
  final VoidCallback? onMakePayment;
  final VoidCallback? onMarkAsComplete;
  final VoidCallback? onMarkInProgress;
  final VoidCallback? onReviewOrder;
  final VoidCallback? onPostOffer;

  @override
  Widget build(BuildContext context) {
    if (details == null) return const SizedBox.shrink();
    final price = details!.price;

    String? text;
    Widget? icon;
    Widget? extra;
    VoidCallback? callback;

    if (isCurrentUserCustomer) {
      switch (details!.status) {
        case RegularOrderStatus.$Available:
        case RegularOrderStatus.$Pending:
        case RegularOrderStatus.$Accepted:
        case RegularOrderStatus.$Active:
          break;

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
          text = 'Review order';
          callback = onReviewOrder;

        case RegularOrderStatus.$Lost:
        default:
          return const SizedBox.shrink();
      }
    } else {
      switch (details!.status) {
        case RegularOrderStatus.$Available:
          text = 'Offer help';
          callback = onPostOffer;

        case RegularOrderStatus.$Pending:
          break;

        case RegularOrderStatus.$Accepted:
          if (details!.priceAgreed) {
            text = 'Mark in progress';
            icon = const Icon(CupertinoIcons.checkmark_circle);
            callback = onMarkInProgress;
          }

        case RegularOrderStatus.$Active:
        case RegularOrderStatus.$AwaitingPayment:
        case RegularOrderStatus.$Completed:
        case RegularOrderStatus.$Lost:
        case RegularOrderStatus.$Created:
        case RegularOrderStatus.$PendingStartConfirmation:
          break;

        case RegularOrderStatus.$Started:
          if (details!.dispute == null) {
            text = 'Mark as complete';
            icon = const Icon(CupertinoIcons.checkmark_circle);
            callback = onMarkAsComplete;
          }

        case RegularOrderStatus.$Rejected:
        case RegularOrderStatus.$Cancelled:
      }
    }

    if (text == null) return const SizedBox.shrink();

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
