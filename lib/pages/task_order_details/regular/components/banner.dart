import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';

class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.order,
    required this.details,
    required this.username,
    required this.onAcceptPrice,
    required this.onProposePrice,
    required this.onChatUser,
  });

  final CustomerOrder order;
  final CustomerOrderDetails details;
  final String username;
  final VoidCallback? onAcceptPrice;
  final VoidCallback onProposePrice;
  final VoidCallback onChatUser;

  TextSpan _buildBoldTextSpan(String text) {
    return TextSpan(
      text: text,
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
  }

  @override
  Widget build(BuildContext context) {
    late final Text body;
    Color color = epicBlue;
    Widget base = .0.verticalSpace;

    switch (order.status) {
      case RegularOrderStatus.$Created:
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              const TextSpan(text: 'Waiting for '),
              _buildBoldTextSpan(username),
              const TextSpan(text: ' to accept your request.')
            ],
          ),
        );

      case RegularOrderStatus.$Accepted:
        // Price has not been set by the vendor.
        if (details.price == null) {
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                _buildBoldTextSpan(username),
                const TextSpan(
                  text: ' accepted your request. '
                      'They\'ll set a price after '
                      'reviewing your location.',
                )
              ],
            ),
          );
          base = OutlinedButton(
            onPressed: onChatUser,
            style: OutlinedButton.styleFrom(
              foregroundColor: epicBlue,
              side: BorderSide(color: epicBlue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0.r),
              ),
            ),
            child: Text('Chat with $username'),
          );
        }

        /// Price has been acknowledged by
        /// either the customer or the vendor.
        else if (details.priceAgreed) {
          body = Text.rich(
            details.priceLastProposedByCurrentUser
                ? TextSpan(
                    children: <InlineSpan>[
                      const TextSpan(
                          text: 'You have set the service price to '),
                      _buildBoldTextSpan(
                          '${details.price!.toPrice()}.\n$username'),
                      const TextSpan(
                        text: ' will mark the order as in-progress '
                            'once they arrive/start the job.',
                      ),
                    ],
                  )
                : TextSpan(
                    children: <InlineSpan>[
                      _buildBoldTextSpan(username),
                      const TextSpan(text: ' set your service price to '),
                      _buildBoldTextSpan(details.price!.toPrice()),
                      const TextSpan(
                        text: '. They\'ll mark the order as in-progress '
                            'once they arrive/start the job.',
                      ),
                    ],
                  ),
          );
          base = OutlinedButton(
            onPressed: onChatUser,
            style: OutlinedButton.styleFrom(
              foregroundColor: epicBlue,
              side: BorderSide(color: epicBlue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0.r),
              ),
            ),
            child: Text('Chat with $username'),
          );
        }

        /// Customer proposed a price of their choice,
        /// rejected the price previously set by the vendor.
        else if (details.priceLastProposedByCurrentUser) {
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                if (!details.priceLastProposedByCurrentUser)
                  _buildBoldTextSpan(username),
                const TextSpan(text: 'Needs retouch')
              ],
            ),
          );
        }

        /// Price has been set by vendor and
        /// needs acknowledgement by the customer.
        else {
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                _buildBoldTextSpan(username),
                const TextSpan(text: ' set your price to '),
                _buildBoldTextSpan(details.price!.toPrice()),
                const TextSpan(text: '. Do you accept it?'),
              ],
            ),
          );
          base = Row(
            spacing: 8.0.w,
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: onAcceptPrice,
                  style: FilledButton.styleFrom(
                    backgroundColor: epicBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0.r),
                    ),
                  ),
                  // child: ,
                  child: onAcceptPrice == null
                      ? SizedBox.square(
                          dimension: 12.0.w,
                          child: CircularProgressIndicator(
                            backgroundColor: epicBlueSecondary,
                            strokeWidth: 2.0.w,
                            color: epicBlue,
                          ),
                        )
                      : const Text('Accept price'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: onProposePrice,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: epicBlue,
                    side: BorderSide(color: epicBlue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0.r),
                    ),
                  ),
                  child: const Text('Propose price'),
                ),
              ),
            ],
          );
        }
      case RegularOrderStatus.$PendingStartConfirmation:
      case RegularOrderStatus.$Started:
      case RegularOrderStatus.$AwaitingPayment:
      case RegularOrderStatus.$Completed:
      case RegularOrderStatus.$Rejected:
      case RegularOrderStatus.$Cancelled:
        color = Colors.red;
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: 'The vendor canceled your request.\n',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: pryRed,
                ),
              ),
              const TextSpan(
                text: 'You may choose another '
                    'vendor or re-post your request.',
              ),
            ],
          ),
        );
    }

    return AnimatedAlertBanner(
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 8.0.h,
          horizontal: 12.0.w,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0.r),
          color: color.withValues(alpha: .1),
        ),
        child: Column(
          spacing: 8.0.h,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            2.0.verticalSpace,
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                Icon(
                  Icons.info,
                  size: 30.0.sp,
                  color: color,
                ),
                Expanded(
                  child: DefaultTextStyle(
                    style: TextStyle(
                      fontSize: 14.0.sp,
                      color: Colors.black.withValues(alpha: .75),
                      fontWeight: FontWeight.w500,
                    ),
                    child: body,
                  ),
                ),
              ],
            ),
            base,
          ],
        ),
      ),
    );
  }
}

class AnimatedAlertBanner extends StatefulWidget {
  const AnimatedAlertBanner({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<AnimatedAlertBanner> createState() => _AnimatedAlertBannerState();
}

class _AnimatedAlertBannerState extends State<AnimatedAlertBanner> {
  final _shouldShowBannerValueNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await Future.delayed(.4.seconds);
    if (!mounted) return;
    _shouldShowBannerValueNotifier.value = true;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _shouldShowBannerValueNotifier,
      builder: (_, shouldShowBanner, __) {
        return CustomAnimatedSwitcher(
          value: shouldShowBanner,
          child: widget.child
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.8, 0.8), duration: 400.ms)
              .moveY(begin: 50, duration: 400.ms),
        );
      },
    );
  }
}
