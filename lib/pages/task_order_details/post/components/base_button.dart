import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/buttons.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    this.orderDetails,
    this.status,
    required this.isCustomer,
    this.onMakePayment,
    this.onMarkAsComplete,
    this.onReviewOrder,
    this.onPostOffer,
  });

  final bool isCustomer;
  final PostOrderDetails? orderDetails;
  final FeedResponseStatus? status;
  final VoidCallback? onMakePayment;
  final VoidCallback? onMarkAsComplete;
  final VoidCallback? onReviewOrder;
  final VoidCallback? onPostOffer;

  @override
  Widget build(BuildContext context) {
    String? text;
    Widget? icon;
    Widget? extra;
    bool isLoading = false;
    VoidCallback? callback;

    if (isCustomer) {
      if (orderDetails == null) return const SizedBox.shrink();

      final price = orderDetails!.extraDetails?.price;

      switch (orderDetails!.status) {
        case FeedResponseStatus.$Available:
        case FeedResponseStatus.$Pending:
        case FeedResponseStatus.$Accepted:
        case FeedResponseStatus.$Active:
          break;

        case FeedResponseStatus.$AwaitingPayment:
          isLoading = price == null;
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
                        fontSize: 14.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 500.ms, curve: Curves.easeOut)
              .scaleXY(delay: 500.ms, curve: Curves.easeOut);

        case FeedResponseStatus.$Completed:
          text = 'Review order';
          callback = onReviewOrder;

        case FeedResponseStatus.$Lost:
      }
    } else {
      switch (status!) {
        case FeedResponseStatus.$Available:
          text = 'Offer help';
          callback = onPostOffer;

        case FeedResponseStatus.$Pending:
          break;

        case FeedResponseStatus.$Accepted:
          text = 'Mark as completed';
          icon = const Icon(CupertinoIcons.checkmark_circle);
          callback = onMarkAsComplete;

        case FeedResponseStatus.$Active:
        case FeedResponseStatus.$AwaitingPayment:
        case FeedResponseStatus.$Completed:
        case FeedResponseStatus.$Lost:
      }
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
