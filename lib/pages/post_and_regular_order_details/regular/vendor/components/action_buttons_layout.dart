import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/buttons.dart';
import '../../../../../core/extensions/animation.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/orders.dart';

class ActionButtonsLayout extends StatelessWidget {
  const ActionButtonsLayout({
    super.key,
    this.details,
    required this.isLoading,
    this.onMarkAsComplete,
    this.onMarkInProgress,
    this.onPostOffer,
    this.onProposeCounterOffer,
    this.onAcceptOffer,
    this.onReject,
  });

  final bool isLoading;
  final VendorOrderDetails? details;
  final VoidCallback? onMarkAsComplete;
  final VoidCallback? onMarkInProgress;
  final VoidCallback? onPostOffer;
  final VoidCallback? onProposeCounterOffer;
  final VoidCallback? onAcceptOffer;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    if (details == null) return const SizedBox.shrink();

    String? text;
    String? secondaryText;
    String? tertiaryText;
    Widget? icon;
    VoidCallback? callback;
    VoidCallback? secondaryCallback;
    VoidCallback? tertiaryCallback;

    switch (details!.status) {
      case RegularOrderStatus.$Available:
        text = 'Offer help';
        callback = onPostOffer;

      case RegularOrderStatus.$Pending:
        break;

      case RegularOrderStatus.$Accepted:
        if (details!.priceAgreed) {
          text = 'Start Order';
          icon = const Icon(CupertinoIcons.play_circle);
          callback = onMarkInProgress;
        }

      case RegularOrderStatus.$Created:
        // Handle price negotiation for Created status
        if (details!.priceItems != null && details!.priceItems!.isNotEmpty) {
          if (!details!.priceAgreed) {
            if (details!.priceLastProposedByCurrentUser == false) {
              // Customer proposed, vendor can counter, accept or reject
              if (!details!.pricingItemsFinalized!) {
                // Not finalized, vendor can counter, accept, or reject
                text = 'Propose Counter Offer';
                callback = onProposeCounterOffer;
                secondaryText = 'Accept Offer';
                secondaryCallback = onAcceptOffer;
                tertiaryText = 'Reject';
                tertiaryCallback = onReject;
              } else {
                // Finalized, vendor can only accept or reject
                text = 'Accept Offer';
                callback = onAcceptOffer;
                secondaryText = 'Reject';
                secondaryCallback = onReject;
              }
            } else if (details!.priceLastProposedByCurrentUser == true) {
              // Vendor proposed, waiting for customer response
              text = null; // Show no buttons, waiting for customer
            }
          }
        }

      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$AwaitingPayment:
      case RegularOrderStatus.$Completed:
      case RegularOrderStatus.$Lost:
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

    if (text == null && secondaryText == null && tertiaryText == null) return const SizedBox.shrink();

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
            if (text != null)
              CustomFilledButton(
                isLoading: isLoading,
                icon: icon,
                text: text,
                onPressed: callback,
              ),
            if (secondaryText != null)
              CustomOutlinedButton(
                text: secondaryText,
                onPressed: secondaryCallback,
              ),
            if (tertiaryText != null)
              CustomOutlinedButton(
                text: tertiaryText,
                onPressed: tertiaryCallback,
              ),
          ],
        ),
      ).animateBaseButton(),
    );
  }
}
