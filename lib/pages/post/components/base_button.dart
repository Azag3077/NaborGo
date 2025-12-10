import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../components/buttons.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../core/extensions/num.dart';
import '../../../data/enums.dart';
import '../../../data/models/offer.dart';

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    this.status,
    this.price,
    this.offer,
    required this.isCurrentUserCustomer,
    this.onMakePayment,
    this.onMarkAsComplete,
    this.onPostOffer,
  });

  final bool isCurrentUserCustomer;
  final num? price;
  final RegularOrderStatus? status;
  final Offer? offer;
  final VoidCallback? onMakePayment;
  final VoidCallback? onMarkAsComplete;
  final VoidCallback? onPostOffer;

  @override
  Widget build(BuildContext context) {
    String? text;
    Widget? icon;
    Widget? extra;
    bool isLoading = false;
    VoidCallback? callback;

    if (isCurrentUserCustomer) {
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
        case RegularOrderStatus.$Lost:
        default:
          return const SizedBox.shrink();
      }
    } else {
      switch (status!) {
        case RegularOrderStatus.$Available:
          if (offer != null) {
            text = 'Update Offer';
            icon = Icon(Icons.edit_rounded, size: 20.sp);
          } else {
            text = 'Offer Help';
            icon = Icon(Icons.volunteer_activism_rounded, size: 20.sp);
            extra = Container(
              padding: EdgeInsets.symmetric(
                vertical: 12.0.h,
                horizontal: 16.0.w,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    epicBlue.withOpacity(0.05),
                    epicBlue.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12.0.r),
                border: Border.all(
                  color: epicBlue.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.sp),
                    decoration: BoxDecoration(
                      color: epicBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 18.sp,
                      color: epicBlue,
                    ),
                  ),
                  12.0.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Help your neighbor earn rewards',
                          style: TextStyle(
                            fontSize: 13.5.spMin,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        4.0.verticalSpace,
                        Text(
                          'Set your price and offer assistance',
                          style: TextStyle(
                            fontSize: 12.spMin,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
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
        case RegularOrderStatus.$Created:
        case RegularOrderStatus.$PendingStartConfirmation:
        case RegularOrderStatus.$Started:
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
