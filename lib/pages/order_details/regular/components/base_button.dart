// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../components/animated_widgets.dart';
// import '../../../../components/buttons.dart';
// import '../../../../core/extensions/animation.dart';
// import '../../../../core/extensions/num.dart';
// import '../../../../data/enums.dart';
// import '../../../../data/models/orders.dart';
//
// class ActionButton extends StatelessWidget {
//   const ActionButton({
//     super.key,
//     required this.orderDetails,
//     required this.onMakePayment,
//     required this.onWhereIsMyVendor,
//     required this.onReviewOrder,
//   });
//
//   final RegularOrder? orderDetails;
//   final VoidCallback onMakePayment;
//   final VoidCallback onWhereIsMyVendor;
//   final VoidCallback onReviewOrder;
//
//   @override
//   Widget build(BuildContext context) {
//     if (orderDetails == null) return const SizedBox.shrink();
//
//     /// TODO: Remove cast.
//     final extraDetails = orderDetails as CustomerOrderDetails;
//     final price = extraDetails!.price;
//
//     String? text;
//     Widget? icon;
//     Widget? extra;
//     bool isLoading = false;
//     VoidCallback? callback;
//
//     switch (orderDetails!.status) {
//       case RegularOrderStatus.$Lost:
//       case RegularOrderStatus.$Active:
//       case RegularOrderStatus.$Pending:
//       case RegularOrderStatus.$Available:
//       case RegularOrderStatus.$Created:
//       case RegularOrderStatus.$Accepted:
//       case RegularOrderStatus.$PendingStartConfirmation:
//         break;
//       case RegularOrderStatus.$Started:
//         if (extraDetails!.isVendorPossiblyAwol &&
//             extraDetails!.dispute == null) {
//           icon = const Icon(Icons.location_pin);
//           text = 'Where is my vendor?';
//           callback = onWhereIsMyVendor;
//         }
//       case RegularOrderStatus.$AwaitingPayment:
//         isLoading = price == null;
//         text = price == null ? 'Pay' : 'Pay ${price.toPrice()} Now';
//         callback = onMakePayment;
//         extra = CustomAnimatedSwitcher(
//           value: price != null,
//           child: price == null
//               ? const SizedBox.shrink()
//               : Container(
//                   padding: EdgeInsets.symmetric(
//                     vertical: 16.0.h,
//                     horizontal: 16.0.w,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade200,
//                     borderRadius: BorderRadius.circular(12.0.r),
//                   ),
//                   child: Text(
//                     'You are about to pay ${price.toPrice()} '
//                     'to complete this request. '
//                     'Please confirm payment to proceed',
//                     style: TextStyle(
//                       fontSize: 14.0.spMin,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//         )
//             .animate()
//             .fadeIn(delay: 500.ms, duration: 500.ms, curve: Curves.easeOut)
//             .scaleXY(delay: 500.ms, curve: Curves.easeOut);
//
//       case RegularOrderStatus.$Completed:
//         if (!extraDetails!.hasReviewed) {
//           text = 'Review order';
//           callback = onReviewOrder;
//         }
//       case RegularOrderStatus.$Rejected:
//       case RegularOrderStatus.$Cancelled:
//     }
//
//     if (text == null) return const SizedBox.square();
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
//             if (extra != null) extra,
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
