import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/buttons.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    this.status,
    this.price,
    required this.isCustomer,
    this.onMakePayment,
    this.onMarkAsComplete,
    this.onReviewOrder,
    this.onPostOffer,
  });

  final bool isCustomer;
  final num? price;
  final RegularOrderStatus? status;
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
      switch (status) {
        case null:
          return const SizedBox.shrink();

        case RegularOrderStatus.$Available:
        case RegularOrderStatus.$Pending:
        case RegularOrderStatus.$Accepted:
        case RegularOrderStatus.$Active:
          break;

        case RegularOrderStatus.$AwaitingPayment:
          isLoading = price == null;
          text = price == null ? 'Pay' : 'Pay ${price!.toPrice()} Now';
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
                      'You are about to pay ${price!.toPrice()} '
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

        case RegularOrderStatus.$Completed:
          text = 'Review order';
          callback = onReviewOrder;

        case RegularOrderStatus.$Lost:

        default:
        print('UNIMPLEMENTED 2 $status');
        return const SizedBox.shrink();
          throw Exception();
      }
    } else {
      switch (status!) {
        case RegularOrderStatus.$Available:
          text = 'Offer help';
          callback = onPostOffer;

        case RegularOrderStatus.$Pending:
          break;

        case RegularOrderStatus.$Accepted:
          text = 'Mark as completed';
          icon = const Icon(CupertinoIcons.checkmark_circle);
          callback = onMarkAsComplete;

        case RegularOrderStatus.$Active:
        case RegularOrderStatus.$AwaitingPayment:
        case RegularOrderStatus.$Completed:
        case RegularOrderStatus.$Lost:

        default:
          print('UNIMPLEMENTED 3 $status');
          return const SizedBox.shrink();
          throw Exception();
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
