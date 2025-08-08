// import 'package:flutter/cupertino.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../../components/buttons.dart';
// import '../../../../../core/extensions/animation.dart';
// import '../../../../../data/enums.dart';
// import '../../../../../data/models/orders.dart';
//
// class ActionButtonsLayout extends StatelessWidget {
//   const ActionButtonsLayout({
//     super.key,
//     this.details,
//     required this.isLoading,
//     this.onMarkAsComplete,
//     this.onMarkInProgress,
//     this.onPostOffer,
//   });
//
//   final bool isLoading;
//   final VendorOrderDetails? details;
//   final VoidCallback? onMarkAsComplete;
//   final VoidCallback? onMarkInProgress;
//   final VoidCallback? onPostOffer;
//
//   @override
//   Widget build(BuildContext context) {
//     if (details == null) return const SizedBox.shrink();
//
//     String? text;
//     Widget? icon;
//     VoidCallback? callback;
//
//     switch (details!.status) {
//       case RegularOrderStatus.$Available:
//         text = 'Offer help';
//         callback = onPostOffer;
//
//       case RegularOrderStatus.$Pending:
//         break;
//
//       case RegularOrderStatus.$Accepted:
//         if (details!.priceAgreed) {
//           text = 'Mark in progress';
//           icon = const Icon(CupertinoIcons.checkmark_circle);
//           callback = onMarkInProgress;
//         }
//
//       case RegularOrderStatus.$Active:
//       case RegularOrderStatus.$AwaitingPayment:
//       case RegularOrderStatus.$Completed:
//       case RegularOrderStatus.$Lost:
//       case RegularOrderStatus.$Created:
//       case RegularOrderStatus.$PendingStartConfirmation:
//         break;
//
//       case RegularOrderStatus.$Started:
//         if (details!.dispute == null) {
//           text = 'Mark as complete';
//           icon = const Icon(CupertinoIcons.checkmark_circle);
//           callback = onMarkAsComplete;
//         }
//
//       case RegularOrderStatus.$Rejected:
//       case RegularOrderStatus.$Cancelled:
//     }
//
//     if (text == null) return const SizedBox.shrink();
//
//     return SafeArea(
//       child: Padding(
//         padding: EdgeInsets.symmetric(
//           vertical: 16.0.h,
//           horizontal: 16.0.w,
//         ),
//         child: Column(
//           spacing: 12.0.h,
//           mainAxisSize: MainAxisSize.min,
//           children: <Widget>[
//             CustomFilledButton(
//               isLoading: isLoading,
//               icon: icon,
//               text: text,
//               onPressed: callback,
//             ),
//           ],
//         ),
//       ).animateBaseButton(),
//     );
//   }
// }
