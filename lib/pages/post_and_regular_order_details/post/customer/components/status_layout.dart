// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../../../components/app_buttons.dart';
// import '../../../../../../constants/color_constants.dart';
// import '../../../../../../core/extensions/num.dart';
// import '../../../../../../data/enums.dart';
// import '../../../../../data/models/orders.dart';
// import '../../../../order_details/components/animated_status_banner_wrapper.dart';
//
// class _BoldTextSpan extends WidgetSpan {
//   _BoldTextSpan(String text)
//       : super(
//           alignment: PlaceholderAlignment.middle,
//           child: Text(
//             text,
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//         );
// }
//
// class CustomerOrderStatusLayout extends StatelessWidget {
//   const CustomerOrderStatusLayout({
//     super.key,
//     required this.details,
//     required this.username,
//     required this.isAccepting,
//     required this.isCanceling,
//     required this.isConfirmingProgress,
//     required this.isReportingNotStarted,
//     required this.currentUserId,
//     required this.onAcceptPrice,
//     required this.onCancelOrder,
//     required this.onProposePrice,
//     required this.onChatUser,
//     required this.onConfirmInProgress,
//     required this.onServiceHasStarted,
//     required this.onViewDisputeThread,
//   });
//
//   final CustomerOrderDetails? details;
//   final String username;
//   final bool isAccepting;
//   final bool isCanceling;
//   final bool isConfirmingProgress;
//   final bool isReportingNotStarted;
//   final String currentUserId;
//   final VoidCallback onAcceptPrice;
//   final VoidCallback onCancelOrder;
//   final VoidCallback onProposePrice;
//   final VoidCallback onChatUser;
//   final VoidCallback onConfirmInProgress;
//   final VoidCallback onServiceHasStarted;
//   final VoidCallback onViewDisputeThread;
//
//   @override
//   Widget build(BuildContext context) {
//     late final Text body;
//     Color color = epicBlue;
//     Color? bgColor;
//     Widget base = .0.verticalSpace;
//     IconData? icon;
//
//     final details = this.details;
//
//     if (details == null) return const SizedBox.shrink();
//
//     switch (details.status) {
//       case RegularOrderStatus.$Lost:
//       case RegularOrderStatus.$Active:
//       case RegularOrderStatus.$Pending:
//       case RegularOrderStatus.$Created:
//       case RegularOrderStatus.$Available:
//         body = Text.rich(
//           TextSpan(
//             children: <InlineSpan>[
//               const TextSpan(text: 'Waiting for '),
//               _BoldTextSpan(username),
//               const TextSpan(text: ' to accept your request.')
//             ],
//           ),
//         );
//
//       case RegularOrderStatus.$Accepted:
//         // Price has not been set by the vendor.
//         if (details.price == null) {
//           body = Text.rich(
//             TextSpan(
//               children: <InlineSpan>[
//                 _BoldTextSpan(username),
//                 const TextSpan(
//                   text: ' accepted your request. '
//                       'They\'ll set a price after '
//                       'reviewing your location.',
//                 )
//               ],
//             ),
//           );
//           base = AppButton.outlinedPrimary(
//             onPressed: onChatUser,
//             text: 'Chat with $username',
//           );
//         }
//
//         /// Price has been acknowledged by
//         /// either the customer or the vendor.
//         else if (details.priceAgreed) {
//           body = Text.rich(
//             TextSpan(
//               children: <InlineSpan>[
//                 if (details.priceLastProposedByCurrentUser) ...[
//                   _BoldTextSpan(username),
//                   const TextSpan(
//                       text: ' has agreed to your proposed price of '),
//                   _BoldTextSpan(details.price!.toPrice()),
//                 ] else ...[
//                   const TextSpan(text: 'You have agreed to the price of '),
//                   _BoldTextSpan(details.price!.toPrice()),
//                   const TextSpan(text: ' set by the '),
//                   _BoldTextSpan(username),
//                 ],
//                 const TextSpan(
//                   text: '. They\'ll mark the order as in-progress '
//                       'once they arrive/start the job.',
//                 ),
//               ],
//             ),
//           );
//           base = AppButton.outlinedPrimary(
//             onPressed: onChatUser,
//             text: 'Chat with $username',
//           );
//         }
//
//         /// Customer proposed a price of their choice,
//         /// rejected the price previously set by the vendor.
//         else if (details.priceLastProposedByCurrentUser) {
//           body = Text.rich(
//             TextSpan(
//               children: <InlineSpan>[
//                 const TextSpan(text: 'You have proposed a new price of '),
//                 _BoldTextSpan(details.price!.toPrice()),
//                 const TextSpan(text: '. Waiting for '),
//                 _BoldTextSpan(username),
//                 const TextSpan(text: ' to accept.'),
//               ],
//             ),
//           );
//           base = AppButton.outlinedPrimary(
//             onPressed: onChatUser,
//             text: 'Chat with $username',
//           );
//         }
//
//         /// Price has been set by vendor and
//         /// needs acknowledgement by the customer.
//         else {
//           body = Text.rich(
//             TextSpan(
//               children: <InlineSpan>[
//                 _BoldTextSpan(username),
//                 const TextSpan(text: ' set your price to '),
//                 _BoldTextSpan(details.price!.toPrice()),
//                 const TextSpan(text: '. Do you accept it?'),
//               ],
//             ),
//           );
//           base = Row(
//             spacing: 8.0.w,
//             children: <Widget>[
//               Expanded(
//                 child: AppButton.outlinedPrimary(
//                   onPressed: isAccepting ? null : onProposePrice,
//                   text: 'Propose price',
//                 ),
//               ),
//               Expanded(
//                 child: AppButton.filled(
//                   onPressed: onAcceptPrice,
//                   isLoading: isAccepting,
//                   text: 'Accept price',
//                 ),
//               ),
//             ],
//           );
//         }
//       case RegularOrderStatus.$PendingStartConfirmation:
//         color = Colors.amber;
//         final canDisable =
//             isCanceling || isReportingNotStarted || isConfirmingProgress;
//
//         if (details.startAgreed == false) {
//           icon = Icons.hourglass_top_rounded;
//           body = Text.rich(
//             TextSpan(
//               text: "You indicated that the service hasn't started yet. "
//                   'We\'re wait for the vendor to begin. You can ',
//               children: <InlineSpan>[
//                 TextSpan(
//                   text: 'cancel',
//                   style: TextStyle(color: pryRed),
//                   recognizer: TapGestureRecognizer()..onTap = onCancelOrder,
//                 ),
//                 const TextSpan(text: ' the order or wait.'),
//               ],
//             ),
//           );
//
//           base = Row(
//             spacing: 8.0.w,
//             children: <Widget>[
//               Expanded(
//                 child: AppButton.outlinedError(
//                   onPressed: canDisable ? null : onCancelOrder,
//                   isLoading: isCanceling,
//                   text: 'Cancel order',
//                 ),
//               ),
//               Expanded(
//                 child: AppButton.outlinedPrimary(
//                   onPressed: canDisable ? null : onChatUser,
//                   padding: EdgeInsets.symmetric(horizontal: 12.0.w),
//                   text: 'Chat with $username',
//                 ),
//               ),
//             ],
//           );
//         } else {
//           icon = Icons.warning;
//           body = Text.rich(
//             TextSpan(
//               children: <InlineSpan>[
//                 _BoldTextSpan(
//                   'The vendor has '
//                   '${details.startAgreementReinitiated ? 're-' : ''}marked '
//                   'this order as In-Progress.',
//                 ),
//                 const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
//                 const TextSpan(
//                   text: 'Please confirm if the service has indeed started. '
//                       'This helps us ensure a fair and secure for both parties.',
//                 ),
//               ],
//             ),
//           );
//
//           base = Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: <Widget>[
//               AppButton.filled(
//                 onPressed: canDisable ? null : onConfirmInProgress,
//                 isLoading: isConfirmingProgress,
//                 text: 'Confirm In Progress',
//               ),
//
//               ///
//               if (!details.startAgreementReinitiated)
//                 AppButton.outlined(
//                   onPressed: canDisable ? null : onServiceHasStarted,
//                   isLoading: isReportingNotStarted,
//                   borderColor: Colors.grey.shade300,
//                   foregroundColor: Colors.blueGrey.shade600,
//                   backgroundColor: const Color(0xFFF1F1F1),
//                   text: "Service Hasn't Started",
//                 ),
//
//               Row(
//                 spacing: 8.0.w,
//                 children: <Widget>[
//                   Expanded(
//                     child: AppButton.outlinedError(
//                       onPressed: canDisable ? null : onCancelOrder,
//                       isLoading: isCanceling,
//                       text: 'Cancel order',
//                     ),
//                   ),
//                   Expanded(
//                     child: AppButton.outlinedPrimary(
//                       onPressed: canDisable ? null : onChatUser,
//                       padding: EdgeInsets.symmetric(horizontal: 12.0.w),
//                       text: 'Chat with $username',
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           );
//         }
//       case RegularOrderStatus.$Started:
//         if (details.dispute != null) {
//           color = Colors.amber;
//           icon = Icons.warning;
//           body = Text.rich(
//             TextSpan(
//               children: <InlineSpan>[
//                 _BoldTextSpan('The job is on hold.'),
//                 const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
//                 TextSpan(
//                   text: currentUserId == details.dispute!.createdById
//                       ? 'You reported an issue with this order. An admin will join the chat shortly to help resolve it.'
//                       : 'This order has a reported issue. An admin is being notified to assist in resolution.',
//                 ),
//               ],
//             ),
//           );
//
//           base = AppButton.outlinedPrimary(
//             onPressed: onViewDisputeThread,
//             text: 'View Dispute Thread',
//           );
//         } else {
//           color = const Color(0xFF30734B);
//           bgColor = const Color(0xFFDAF5E1);
//           icon = Icons.play_circle;
//           body = Text.rich(
//             TextSpan(
//               children: <InlineSpan>[
//                 _BoldTextSpan('Your job is now in progress.'),
//                 const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
//                 _BoldTextSpan(username),
//                 const TextSpan(text: ' started cleaning at 135 pm'),
//               ],
//             ),
//           );
//
//           base = AppButton.outlinedPrimary(
//             onPressed: onChatUser,
//             text: 'Chat with $username',
//           );
//         }
//
//       case RegularOrderStatus.$AwaitingPayment:
//         body = Text.rich(
//           TextSpan(
//             children: <InlineSpan>[
//               _BoldTextSpan('The vendor has marked this job as completed.'),
//               const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
//               const TextSpan(
//                 text: 'Please review the service and proceed '
//                     'with payment if everything is in order.',
//               ),
//             ],
//           ),
//         );
//       case RegularOrderStatus.$Completed:
//         body = const Text('This order has been completed successfully');
//       case RegularOrderStatus.$Rejected:
//       case RegularOrderStatus.$Cancelled:
//         color = Colors.red;
//         body = Text.rich(
//           TextSpan(
//             children: <InlineSpan>[
//               TextSpan(
//                 text: '${details.cancelledByCurrentUser ? 'You' : 'The vendor'}'
//                     ' canceled your request.\n',
//                 style: TextStyle(
//                   fontWeight: FontWeight.w600,
//                   color: pryRed,
//                 ),
//               ),
//               const TextSpan(
//                 text: 'You may choose another '
//                     'vendor or re-post your request.',
//               ),
//             ],
//           ),
//         );
//     }
//     return AnimatedStatusBannerWrapper(
//       icon: icon ?? Icons.info,
//       color: color,
//       bgColor: bgColor,
//       body: body,
//       action: base,
//     );
//   }
// }
