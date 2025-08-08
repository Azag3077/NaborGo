// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../components/animated_widgets.dart';
// import '../../../../constants/color_constants.dart';
// import '../../../../core/extensions/datetime.dart';
// import '../../../../core/extensions/num.dart';
// import '../../../../data/enums.dart';
// import '../../../../screens/chat/components/profile_image.dart';
// import '../customer/unread_chat_count_notifier.dart';
//
// class ProfileAndContactRow extends ConsumerStatefulWidget {
//   const ProfileAndContactRow({
//     super.key,
//     required this.userType,
//     required this.imageUrl,
//     this.averageRating,
//     required this.username,
//     required this.showStatus,
//     required this.showContactIcons,
//     required this.status,
//     required this.statusDateChanged,
//     this.distance,
//     this.orderId,
//     this.onChatUser,
//     this.onCallUser,
//   });
//
//   final String userType;
//   final String? imageUrl;
//   final double? averageRating;
//   final String username;
//   final bool showStatus;
//   final bool showContactIcons;
//   final RegularOrderStatus status;
//   final DateTime statusDateChanged;
//   final num? distance;
//   final String? orderId;
//   final VoidCallback? onChatUser;
//   final VoidCallback? onCallUser;
//
//   @override
//   ConsumerState<ProfileAndContactRow> createState() => _ProfileAndContactRowState();
// }
//
// class _ProfileAndContactRowState extends ConsumerState<ProfileAndContactRow> {
//   @override
//   Widget build(BuildContext context) {
//     final unreadChatCounts = ref.watch(unreadOrderChatCountProvider);
//     final chatCount = unreadChatCounts[widget.orderId] ?? 0;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: <Widget>[
//         Text(
//           widget.userType,
//           style: Theme.of(context).textTheme.titleMedium,
//         ),
//         SizedBox(height: 6.0.h),
//         Row(
//           spacing: 8.0.w,
//           children: <Widget>[
//             ProfileImage(
//               imageUrl: widget.imageUrl,
//               dimension: 48.0.w,
//             ),
//             Expanded(
//               child: Column(
//                 spacing: 4.0.h,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: <Widget>[
//                   Row(
//                     children: <Widget>[
//                       Flexible(
//                         child: Text(
//                           widget.username,
//                           style: const TextStyle(
//                             height: 1.0,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       if (widget.averageRating != null)
//                         Row(
//                           children: <Widget>[
//                             4.0.horizontalSpace,
//                             Icon(
//                               Icons.star,
//                               size: 16.0.sp,
//                               color: Colors.amber.shade700,
//                             ),
//                             Text(
//                               widget.averageRating.toString(),
//                               style: TextStyle(
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: 11.0.spMin,
//                               ),
//                             ),
//                           ],
//                         ),
//                     ],
//                   ),
//                   Row(
//                     spacing: 8.0.w,
//                     children: <Widget>[
//                       CustomAnimatedSwitcher(
//                         axis: Axis.horizontal,
//                         value: widget.showStatus,
//                         borderRadius: BorderRadius.circular(5.0.r),
//                         placeholder: Center(
//                           child: SizedBox.square(
//                             dimension: 10.0.w,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 1.6.w,
//                               color: epicBlue,
//                               backgroundColor: epicBlueSecondary,
//                             ),
//                           ),
//                         ),
//                         child: Container(
//                           padding: EdgeInsets.symmetric(
//                             vertical: 2.0.h,
//                             horizontal: 8.0.w,
//                           ),
//                           color: widget.status.bgColor,
//                           child: Text(
//                             widget.status.text,
//                             style: TextStyle(
//                               color: widget.status.fgColor,
//                               fontWeight: FontWeight.normal,
//                               fontSize: 11.0.spMin,
//                             ),
//                           ),
//                         ),
//                       ),
//                       Text(
//                         '${widget.statusDateChanged.timeAgo1()}${widget.distance != null ? ' | ${widget.distance!.formatDistance()}' : ''}',
//                         style: TextStyle(
//                           fontSize: 12.0.spMin,
//                           fontWeight: FontWeight.w400,
//                           color: const Color(0xFF848484),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//             if (!widget.status.isCompleted &&
//                 !widget.status.isRejected &&
//                 !widget.status.isCancelled &&
//                 widget.showContactIcons)
//               Row(
//                 spacing: 8.0.w,
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: <Widget>[
//                   Stack(
//                     clipBehavior: Clip.none,
//                     children: [
//                       IconButton(
//                         onPressed: widget.onChatUser,
//                         style: IconButton.styleFrom(
//                           foregroundColor: epicBlue,
//                           backgroundColor: Colors.grey.shade400.withAlpha(50),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12.0.r),
//                           ),
//                           minimumSize: Size.zero,
//                           iconSize: 18.0.sp,
//                           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                         ),
//                         icon: const Icon(Icons.chat_bubble),
//                       ),
//                       if (chatCount > 0)
//                         Positioned(
//                           top: -2,
//                           right: -2,
//                           child: Container(
//                             padding: const EdgeInsets.all(4.0),
//                             decoration: const BoxDecoration(
//                               color: Colors.red,
//                               shape: BoxShape.circle,
//                             ),
//                             constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
//                             child: Center(
//                               child: Text(
//                                 chatCount > 99 ? '99+' : chatCount.toString(),
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 10,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                   IconButton(
//                     onPressed: widget.onCallUser,
//                     style: IconButton.styleFrom(
//                       foregroundColor: epicBlue,
//                       backgroundColor: Colors.grey.shade400.withAlpha(50),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12.0.r),
//                       ),
//                       minimumSize: Size.zero,
//                       iconSize: 18.0.sp,
//                       tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                     ),
//                     icon: const Icon(CupertinoIcons.phone_fill),
//                   ),
//                 ],
//               ),
//           ],
//         ),
//       ],
//     );
//   }
// }