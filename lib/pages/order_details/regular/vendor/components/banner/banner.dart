import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../components/app_buttons.dart';
import '../../../../../../constants/color_constants.dart';
import '../../../../../../core/extensions/num.dart';
import '../../../../../../data/enums.dart';
import '../../../../../../data/models/vendor_orders.dart';
import '../../../../components/animated_status_banner_wrapper.dart';
import 'provider.dart';

class VendorRegularOrderStatusBanner extends ConsumerWidget {
  const VendorRegularOrderStatusBanner({
    super.key,
    required this.orderId,
    required this.details,
    required this.status,
    required this.username,
    required this.isAccepting,
    required this.isCanceling,
    required this.isConfirmingProgress,
    required this.isReportingNotStarted,
    required this.currentUserId,
    required this.onAcceptPrice,
    required this.onAcceptOrder,
    required this.onCancelOrder,
    required this.onProposePrice,
    required this.onChatUser,
    required this.onConfirmInProgress,
    required this.onServiceHasStarted,
    required this.onViewDisputeThread,
  });

  final String orderId;
  final VendorOrderDetails details;
  final RegularOrderStatus status;
  final String username;
  final bool isAccepting;
  final bool isCanceling;
  final bool isConfirmingProgress;
  final bool isReportingNotStarted;
  final String currentUserId;
  final VoidCallback onAcceptPrice;
  final VoidCallback onAcceptOrder;
  final VoidCallback onCancelOrder;
  final VoidCallback onProposePrice;
  final VoidCallback onChatUser;
  final VoidCallback onConfirmInProgress;
  final VoidCallback onServiceHasStarted;
  final VoidCallback onViewDisputeThread;

  TextSpan _buildBoldTextSpan(String text) {
    return TextSpan(
      text: text,
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = vendorStatusBannerStateProvider(orderId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    late final Text body;
    Color color = epicBlue;
    Color? bgColor;
    Widget base = .0.verticalSpace;
    IconData? icon;

    // if (details == null) return const SizedBox.shrink();

    switch (status) {
      // case RegularOrderStatus.$Created:
      //   color = Colors.red;
      //   body = Text(
      //     'You rejected this request.\n',
      //     style: TextStyle(
      //       // fontWeight: FontWeight.w600,
      //       color: pryRed,
      //     ),
      //   );
      //   // color = Colors.red;
      //   // body = Text.rich(
      //   //   TextSpan(
      //   //     children: <InlineSpan>[
      //   //       TextSpan(
      //   //         text: '${false ? 'You' : 'The vendor'}'
      //   //             ' canceled your request.\n',
      //   //         style: TextStyle(
      //   //           fontWeight: FontWeight.w600,
      //   //           color: pryRed,
      //   //         ),
      //   //       ),
      //   //       const TextSpan(
      //   //         text: 'You may choose another '
      //   //             'vendor or re-post your request.',
      //   //       ),
      //   //     ],
      //   //   ),
      //   // );
      case RegularOrderStatus.$Lost:
        // case RegularOrderStatus.$Created:
        // Price has not been set by the vendor.
        // if (details.price == null) {
        if (true) {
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
          base = AppButton.outlinedPrimary(
            onPressed: onChatUser,
            text: 'Chat with $username',
          );
        }

      /// Price has been acknowledged by
      /// either the customer or the vendor.
      // else if (details.priceAgreed) {
      //   body = Text.rich(
      //     TextSpan(
      //       children: <InlineSpan>[
      //         if (details.priceLastProposedByCurrentUser) ...[
      //           _buildBoldTextSpan(username),
      //           const TextSpan(
      //               text: ' has agreed to your proposed price of '),
      //           _buildBoldTextSpan(details.price!.toPrice()),
      //         ] else ...[
      //           const TextSpan(text: 'You have agreed to the price of '),
      //           _buildBoldTextSpan(details.price!.toPrice()),
      //           const TextSpan(text: ' set by the '),
      //           _buildBoldTextSpan(username),
      //         ],
      //         const TextSpan(
      //           text: '. They\'ll mark the order as in-progress '
      //               'once they arrive/start the job.',
      //         ),
      //       ],
      //     ),
      //   );
      //   base = AppButton.outlinedPrimary(
      //     onPressed: onChatUser,
      //     text: 'Chat with $username',
      //   );
      // }

      /// Customer proposed a price of their choice,
      /// rejected the price previously set by the vendor.
      // else if (details.priceLastProposedByCurrentUser) {
      //   body = Text.rich(
      //     TextSpan(
      //       children: <InlineSpan>[
      //         const TextSpan(text: 'You have proposed a new price of '),
      //         _buildBoldTextSpan(details.price!.toPrice()),
      //         const TextSpan(text: '. Waiting for '),
      //         _buildBoldTextSpan(username),
      //         const TextSpan(text: ' to accept.'),
      //       ],
      //     ),
      //   );
      //   base = AppButton.outlinedPrimary(
      //     onPressed: onChatUser,
      //     text: 'Chat with $username',
      //   );
      // }

      /// Price has been set by vendor and
      /// needs acknowledgement by the customer.
      // else {
      //   body = Text.rich(
      //     TextSpan(
      //       children: <InlineSpan>[
      //         _buildBoldTextSpan(username),
      //         const TextSpan(text: ' set your price to '),
      //         _buildBoldTextSpan(details.price!.toPrice()),
      //         const TextSpan(text: '. Do you accept it?'),
      //       ],
      //     ),
      //   );
      //   base = Row(
      //     spacing: 8.0.w,
      //     children: <Widget>[
      //       Expanded(
      //         child: AppButton.outlinedPrimary(
      //           onPressed: isAccepting ? null : onProposePrice,
      //           text: 'Propose price',
      //         ),
      //       ),
      //       Expanded(
      //         child: AppButton.filled(
      //           onPressed: onAcceptPrice,
      //           isLoading: isAccepting,
      //           text: 'Accept price',
      //         ),
      //       ),
      //     ],
      //   );
      // }

      case RegularOrderStatus.$Created:
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              _buildBoldTextSpan(username),
              const TextSpan(
                  text:
                      ' has requested your service. Accept to set your price or decline if not interested.'),
            ],
          ),
        );

        base = Row(
          spacing: 8.0.w,
          children: <Widget>[
            Expanded(
              child: AppButton.outlinedError(
                onPressed: isAccepting ? null : notifier.onDeclineOrder,
                text: 'Decline',
              ),
            ),
            Expanded(
              child: AppButton.filled(
                onPressed: () => notifier.onAcceptOrder(context),
                isLoading: isAccepting,
                text: 'Accept',
              ),
            ),
          ],
        );

      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Available:
        break;

      case RegularOrderStatus.$Accepted:

        /// Price has not been set by the vendor.
        if (details.price == null) {
          body = const Text(
            'Set a price so you can begin the order. '
            'We recommend chatting with the customer '
            'customer first to get a clearer view '
            'of the order before setting your price.',
          );
          base = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppButton.filled(
                onPressed: onChatUser,
                text: 'Chat with $username',
              ),
              AppButton.outlinedPrimary(
                onPressed: onChatUser,
                text: 'Set your price',
              ),
            ],
          );
        }

        /// Price has been acknowledged by
        /// either the customer or the vendor.
        else if (details.priceAgreed) {
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                if (details.priceLastProposedByCurrentUser) ...[
                  _buildBoldTextSpan(username),
                  const TextSpan(
                      text: ' has agreed to your proposed price of '),
                  _buildBoldTextSpan(details.price!.toPrice()),
                ] else ...[
                  const TextSpan(text: 'You have agreed to the price of '),
                  _buildBoldTextSpan(details.price!.toPrice()),
                  const TextSpan(text: ' set by the '),
                  _buildBoldTextSpan(username),
                ],
                const TextSpan(
                  text: '. They\'ll mark the order as in-progress '
                      'once they arrive/start the job.',
                ),
              ],
            ),
          );
          base = AppButton.outlinedPrimary(
            onPressed: onChatUser,
            text: 'Chat with $username',
          );
        }

        /// Customer proposed a price of their choice,
        /// rejected the price previously set by the vendor.
        else if (details.priceLastProposedByCurrentUser) {
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                const TextSpan(text: 'You have proposed a new price of '),
                _buildBoldTextSpan(details.price!.toPrice()),
                const TextSpan(text: '. Waiting for '),
                _buildBoldTextSpan(username),
                const TextSpan(text: ' to accept.'),
              ],
            ),
          );
          base = AppButton.outlinedPrimary(
            onPressed: onChatUser,
            text: 'Chat with $username',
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
                child: AppButton.outlinedPrimary(
                  onPressed: isAccepting ? null : onProposePrice,
                  text: 'Propose price',
                ),
              ),
              Expanded(
                child: AppButton.filled(
                  onPressed: onAcceptPrice,
                  isLoading: isAccepting,
                  text: 'Accept price',
                ),
              ),
            ],
          );
        }

      case RegularOrderStatus.$PendingStartConfirmation:
        color = Colors.amber;
        final canDisable =
            isCanceling || isReportingNotStarted || isConfirmingProgress;

      // if (details.startAgreed == false) {
      //   icon = Icons.hourglass_top_rounded;
      //   body = Text.rich(
      //     TextSpan(
      //       text: "You indicated that the service hasn't started yet. "
      //           'We\'re wait for the vendor to begin. You can ',
      //       children: <InlineSpan>[
      //         TextSpan(
      //           text: 'cancel',
      //           style: TextStyle(color: pryRed),
      //           recognizer: TapGestureRecognizer()..onTap = onCancelOrder,
      //         ),
      //         const TextSpan(text: ' the order or wait.'),
      //       ],
      //     ),
      //   );
      //
      //   base = Row(
      //     spacing: 8.0.w,
      //     children: <Widget>[
      //       Expanded(
      //         child: AppButton.outlinedError(
      //           onPressed: canDisable ? null : onCancelOrder,
      //           isLoading: isCanceling,
      //           text: 'Cancel order',
      //         ),
      //       ),
      //       Expanded(
      //         child: AppButton.outlinedPrimary(
      //           onPressed: canDisable ? null : onChatUser,
      //           padding: EdgeInsets.symmetric(horizontal: 12.0.w),
      //           text: 'Chat with $username',
      //         ),
      //       ),
      //     ],
      //   );
      // } else {
      //   icon = Icons.warning;
      //   body = Text.rich(
      //     TextSpan(
      //       children: <InlineSpan>[
      //         _buildBoldTextSpan(
      //           'The vendor has '
      //           '${details.startAgreementReinitiated ? 're-' : ''}marked '
      //           'this order as In-Progress.',
      //         ),
      //         const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
      //         const TextSpan(
      //           text: 'Please confirm if the service has indeed started. '
      //               'This helps us ensure a fair and secure for both parties.',
      //         ),
      //       ],
      //     ),
      //   );
      //
      //   base = Column(
      //     crossAxisAlignment: CrossAxisAlignment.stretch,
      //     children: <Widget>[
      //       AppButton.filled(
      //         onPressed: canDisable ? null : onConfirmInProgress,
      //         isLoading: isConfirmingProgress,
      //         text: 'Confirm In Progress',
      //       ),
      //
      //       ///
      //       if (!details.startAgreementReinitiated)
      //         AppButton.outlined(
      //           onPressed: canDisable ? null : onServiceHasStarted,
      //           isLoading: isReportingNotStarted,
      //           borderColor: Colors.grey.shade300,
      //           foregroundColor: Colors.blueGrey.shade600,
      //           backgroundColor: const Color(0xFFF1F1F1),
      //           text: "Service Hasn't Started",
      //         ),
      //
      //       Row(
      //         spacing: 8.0.w,
      //         children: <Widget>[
      //           Expanded(
      //             child: AppButton.outlinedError(
      //               onPressed: canDisable ? null : onCancelOrder,
      //               isLoading: isCanceling,
      //               text: 'Cancel order',
      //             ),
      //           ),
      //           Expanded(
      //             child: AppButton.outlinedPrimary(
      //               onPressed: canDisable ? null : onChatUser,
      //               padding: EdgeInsets.symmetric(horizontal: 12.0.w),
      //               text: 'Chat with $username',
      //             ),
      //           ),
      //         ],
      //       ),
      //     ],
      //   );
      // }
      case RegularOrderStatus.$Started:
      // if (details.dispute != null) {
      //   color = Colors.amber;
      //   icon = Icons.warning;
      //   body = Text.rich(
      //     TextSpan(
      //       children: <InlineSpan>[
      //         _buildBoldTextSpan('The job is on hold.'),
      //         const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
      //         TextSpan(
      //           text: currentUserId == details.dispute!.createdById ?
      //             'You reported an issue with this order. An admin will join the chat shortly to help resolve it.'
      //             : 'This order has a reported issue. An admin is being notified to assist in resolution.',
      //         ),
      //       ],
      //     ),
      //   );
      //
      //   base = AppButton.outlinedPrimary(
      //     onPressed: onViewDisputeThread,
      //     text: 'View Dispute Thread',
      //   );
      // } else {
      //   color = const Color(0xFF30734B);
      //   bgColor = const Color(0xFFDAF5E1);
      //   icon = Icons.play_circle;
      //   body = Text.rich(
      //     TextSpan(
      //       children: <InlineSpan>[
      //         _buildBoldTextSpan('Your job is now in progress.'),
      //         const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
      //         _buildBoldTextSpan(username),
      //         const TextSpan(text: ' started cleaning at 135 pm'),
      //       ],
      //     ),
      //   );
      //
      //   base = AppButton.outlinedPrimary(
      //     onPressed: onChatUser,
      //     text: 'Chat with $username',
      //   );
      // }
      case RegularOrderStatus.$AwaitingPayment:
        body = const Text.rich(
          TextSpan(
            text: 'Vendor is done and waiting for payment\n\nUnImplemented UI',
          ),
        );
      case RegularOrderStatus.$Completed:
        body = const Text('This order has been completed successfully');
      case RegularOrderStatus.$Rejected:
        color = Colors.red;
        body = Text(
          'You rejected your request.\n',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: pryRed,
          ),
        );
      case RegularOrderStatus.$Cancelled:
      //   color = Colors.red;
      //   body = Text.rich(
      //     TextSpan(
      //       children: <InlineSpan>[
      //         TextSpan(
      //           text: '${details.cancelledByCurrentUser ? 'You' : 'The vendor'}'
      //               ' canceled your request.\n',
      //           style: TextStyle(
      //             fontWeight: FontWeight.w600,
      //             color: pryRed,
      //           ),
      //         ),
      //       ],
      //     ),
      //   );
    }
    return AnimatedStatusBannerWrapper(
      icon: icon ?? Icons.info,
      color: color,
      bgColor: bgColor,
      body: body,
      action: base,
    );
  }
}

// class AnimatedAlertBanner extends ConsumerWidget {
//   const AnimatedAlertBanner({
//     super.key,
//     required this.child,
//     required this.shouldShowBanner,
//     this.onComplete,
//     this.target,
//     this.duration,
//     this.borderRadius = BorderRadius.zero,
//   });
//
//   final Widget child;
//   final bool shouldShowBanner;
//   final VoidCallback? onComplete;
//   final double? target;
//   final Duration? duration;
//   final BorderRadius borderRadius;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // final shouldShowBanner = ref.watch(shouldShowBannerStateProvider).value;
//
//     return CustomAnimatedSwitcher(
//       borderRadius: borderRadius,
//       duration: duration ?? 200.ms,
//       value: target != null || (shouldShowBanner ?? false),
//       child: child
//           .animate(
//             onComplete: (_) => onComplete?.call(),
//             onPlay: (con) => con.forward(from: 1),
//           )
//           .fadeIn(duration: 600.ms)
//           .scale(begin: const Offset(0.8, 0.8), duration: 400.ms)
//           .moveY(begin: 50, duration: 400.ms),
//     );
//   }
// }
