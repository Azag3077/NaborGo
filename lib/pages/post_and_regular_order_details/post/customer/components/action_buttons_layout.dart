// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../../components/animated_widgets.dart';
// import '../../../../../components/buttons.dart';
// import '../../../../../core/extensions/animation.dart';
// import '../../../../../core/extensions/num.dart';
// import '../../../../../data/enums.dart';
//
// class CustomerPostActionButtonsLayout extends StatelessWidget {
//   const CustomerPostActionButtonsLayout({
//     super.key,
//     this.status,
//     this.price,
//     required this.onMakePayment,
//     required this.onReviewOrder,
//   });
//
//   final num? price;
//   final RegularOrderStatus? status;
//   final VoidCallback onMakePayment;
//   final VoidCallback onReviewOrder;
//
//   @override
//   Widget build(BuildContext context) {
//     String? text;
//     Widget? icon;
//     Widget? extra;
//     bool isLoading = false;
//     VoidCallback? callback;
//
//     switch (status) {
//       case null:
//       case RegularOrderStatus.$Available:
//       case RegularOrderStatus.$Pending:
//       case RegularOrderStatus.$Accepted:
//       case RegularOrderStatus.$Active:
//         break;
//
//       case RegularOrderStatus.$AwaitingPayment:
//         isLoading = price == null;
//         text = price == null ? 'Pay' : 'Pay ${price!.toPrice()} Now';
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
//                     'You are about to pay ${price!.toPrice()} '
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
//         text = 'Review order';
//         callback = onReviewOrder;
//
//       case RegularOrderStatus.$Lost:
//       default:
//         break;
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
