import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/buttons.dart';
import '../../../components/place_holders.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/models/vendor_orders.dart';

class CustomerOrderCard extends StatelessWidget {
  const CustomerOrderCard({
    super.key,
    required this.order,
    required this.status,
    this.isExpanded = false,
    required this.onPressed,
    required this.onExpand,
    required this.onCall,
    required this.onChat,
    required this.onAccept,
    required this.onCancel,
  });

  final CustomerOrder order;
  final CustomerOrderStatus status;
  final bool isExpanded;
  final VoidCallback onPressed;
  final VoidCallback onExpand;
  final VoidCallback onCall;
  final VoidCallback onChat;
  final VoidCallback onAccept;
  final VoidCallback onCancel;

  Row _labelRow({required String key, required String value}) {
    return Row(
      children: <Widget>[
        Text(key, style: Work4MeTextStyle.caption2Medium),
        SizedBox(width: 4.0.w),
        Text(value),
      ],
    );
  }

  Widget _contactButtons() {
    return Row(
      children: <Widget>[
        IconButton(
          onPressed: onCall,
          style: IconButton.styleFrom(
            backgroundColor: placeboBlueColor,
          ),
          padding: EdgeInsets.all(12.0.sp),
          icon: SvgPicture.asset(Work4MeSvgAssets.call),
        ),
        SizedBox(width: 8.0.w),
        IconButton(
          onPressed: onChat,
          padding: EdgeInsets.all(12.0.sp),
          style: IconButton.styleFrom(
            backgroundColor: placeboBlueColor,
          ),
          icon: SvgPicture.asset(Work4MeSvgAssets.chat),
        ),
      ],
    );
  }

  Widget _cancelButton() {
    return CustomFilledButton(
      text: Work4MeText.cancelOrder,
      onPressed: onCancel,
      backgroundColor: cancelBtnBGColor,
      foregroundColor: cancelBtnFGColor,
      showBorder: false,
    );
  }

  Widget _completeButton() {
    return CustomFilledButton(
      text: Work4MeText.acceptOrder,
      onPressed: onAccept,
      backgroundColor: acceptBtnBGColor,
      foregroundColor: acceptBtnFGColor,
      showBorder: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      elevation: 0,
      onPressed: onPressed,
      color: announcementCardBGColor,
      padding: EdgeInsets.all(12.0.sp),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ImageLoader(
                order.photoFileUri,
                fit: BoxFit.cover,
                width: 92.0.w,
                height: 92.0.h,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.0.r),
                ),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          order.vendorName,
                          style: Work4MeTextStyle.body2SemiBold
                              .copyWith(fontSize: 18.0.sp),
                        ),
                        if (status == CustomerOrderStatus.completed)
                          SvgPicture.asset(Work4MeSvgAssets.greenCheckbox)
                        else
                          IconButton(
                            onPressed: onExpand,
                            style: IconButton.styleFrom(
                              backgroundColor: epicBlue,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: Icon(isExpanded
                                ? Icons.expand_less
                                : Icons.expand_more),
                          ),
                      ],
                    ),
                    SizedBox(height: 8.0.h),
                    Divider(
                      height: 0,
                      color: Colors.grey.shade300,
                    ),
                    SizedBox(height: 16.0.h),
                    _labelRow(
                      key: Work4MeText.dateAndTime,
                      value: order.createdOn.toMonDayAndTime,
                    ),
                    _labelRow(
                      key: Work4MeText.location,
                      value: order.city ?? 'UNKNOWN',
                    ),
                  ],
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: Container(
              child: isExpanded
                  ? Column(
                      key: ValueKey<String>(order.id),
                      children: <Widget>[
                        SizedBox(height: 10.0.h),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _cancelButton(),
                            ),
                            SizedBox(width: 8.0.w),
                            if (status == CustomerOrderStatus.onGoing)
                              Expanded(
                                child: _completeButton(),
                              ),
                            if (status == CustomerOrderStatus.pending)
                              _contactButtons(),
                          ],
                        ),
                      ],
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class VendorOrderCard extends StatelessWidget {
  const VendorOrderCard({
    super.key,
    required this.order,
    required this.status,
    this.isExpanded = false,
    this.onPressed,
    this.onExpand,
    this.onCall,
    this.onChat,
    this.onAccept,
    this.onCancel,
  });

  final VendorOrder order;
  final VendorOrderStatus status;
  final bool isExpanded;
  final VoidCallback? onPressed;
  final VoidCallback? onExpand;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onAccept;
  final VoidCallback? onCancel;

  Row _labelRow({required String key, required String value}) {
    return Row(
      children: <Widget>[
        Text(key, style: Work4MeTextStyle.caption2Medium),
        SizedBox(width: 4.0.w),
        Text(value),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      elevation: 0,
      onPressed: onPressed,
      color: announcementCardBGColor,
      padding: EdgeInsets.all(12.0.sp),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ImageLoader(
                order.photoFileUri,
                fit: BoxFit.cover,
                width: 92.0.w,
                height: 92.0.h,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.0.r),
                ),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          order.customerFullName,
                          style: Work4MeTextStyle.body2SemiBold
                              .copyWith(fontSize: 18.0.sp),
                        ),
                        if (status == VendorOrderStatus.completed)
                          SvgPicture.asset(Work4MeSvgAssets.greenCheckbox)
                        else
                          IconButton(
                            onPressed: onExpand,
                            style: IconButton.styleFrom(
                              backgroundColor: epicBlue,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: Icon(isExpanded
                                ? Icons.expand_less
                                : Icons.expand_more),
                          ),
                      ],
                    ),
                    SizedBox(height: 8.0.h),
                    Divider(
                      height: 0,
                      color: Colors.grey.shade300,
                    ),
                    SizedBox(height: 16.0.h),
                    _labelRow(
                      key: Work4MeText.dateAndTime,
                      value: order.acceptedDate?.toMonDayAndTime ?? 'UNKNOWN',
                    ),
                    _labelRow(
                      key: Work4MeText.location,
                      value: order.city ?? 'UNKNOWN',
                    ),
                  ],
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: Container(
              child: isExpanded
                  ? _CollapseChild(
                      order: order,
                      status: status,
                      onPressed: onPressed,
                      onExpand: onExpand,
                      onCall: onCall,
                      onChat: onChat,
                      onAccept: onAccept,
                      onCancel: onCancel,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

// class _VendorOrderCard extends StatelessWidget {
//   const _VendorOrderCard({
//     super.key,
//     required this.order,
//     required this.status,
//     this.isExpanded = false,
//     this.onPressed,
//     this.onExpand,
//     this.onCall,
//     this.onChat,
//     this.onAccept,
//     this.onCancel,
//   });
//
//   final VendorOrder order;
//   final VendorOrderStatus status;
//   final bool isExpanded;
//   final VoidCallback? onPressed;
//   final VoidCallback? onExpand;
//   final VoidCallback? onCall;
//   final VoidCallback? onChat;
//   final VoidCallback? onAccept;
//   final VoidCallback? onCancel;
//
//   bool get _isPending => status == VendorOrderStatus.pending;
//
//   Row _labelRow({required String key, required String value}) {
//     return Row(
//       children: <Widget>[
//         Text(key, style: Work4MeTextStyle.caption2Medium),
//         SizedBox(width: 4.0.w),
//         Text(value),
//       ],
//     );
//   }
//
//   Widget _contactButtons() {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: <Widget>[
//         IconButton(
//           onPressed: onCall,
//           style: IconButton.styleFrom(
//             backgroundColor: placeboBlueColor,
//           ),
//           padding: EdgeInsets.all(12.0.sp),
//           icon: SvgPicture.asset(Work4MeSvgAssets.call),
//         ),
//         SizedBox(width: 8.0.w),
//         IconButton(
//           onPressed: onChat,
//           padding: EdgeInsets.all(12.0.sp),
//           style: IconButton.styleFrom(
//             backgroundColor: placeboBlueColor,
//           ),
//           icon: SvgPicture.asset(Work4MeSvgAssets.chat),
//         ),
//       ],
//     );
//   }
//
//   Widget _acceptButton() {
//     return CustomFilledButton(
//       text: Work4MeText.acceptOrder,
//       onPressed: onAccept,
//       backgroundColor: acceptBtnBGColor,
//       foregroundColor: acceptBtnFGColor,
//       showBorder: false,
//     );
//   }
//
//   Widget _cancelButton() {
//     return CustomFilledButton(
//       text: Work4MeText.cancelOrder,
//       onPressed: onCancel,
//       backgroundColor: cancelBtnBGColor,
//       foregroundColor: cancelBtnFGColor,
//       showBorder: false,
//     );
//   }
//
//   Widget _completeButton() {
//     return CustomFilledButton(
//       text: Work4MeText.acceptOrder,
//       onPressed: onAccept,
//       backgroundColor: acceptBtnBGColor,
//       foregroundColor: acceptBtnFGColor,
//       showBorder: false,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialButton(
//       elevation: 0,
//       onPressed: onPressed,
//       color: announcementCardBGColor,
//       padding: EdgeInsets.all(12.0.sp),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12.0.r),
//       ),
//       child: Column(
//         children: <Widget>[
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: <Widget>[
//               ImageLoader(
//                 order.photoFileUri,
//                 fit: BoxFit.cover,
//                 width: 92.0.w,
//                 height: 92.0.h,
//                 clipBehavior: Clip.hardEdge,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(15.0.r),
//                 ),
//               ),
//               SizedBox(width: 8.0.w),
//               Expanded(
//                 child: Column(
//                   children: <Widget>[
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: <Widget>[
//                         Text(
//                           order.customerFullName,
//                           style: Work4MeTextStyle.body2SemiBold
//                               .copyWith(fontSize: 18.0.sp),
//                         ),
//                         if (status == VendorOrderStatus.completed)
//                           SvgPicture.asset(Work4MeSvgAssets.greenCheckbox)
//                         else
//                           IconButton(
//                             onPressed: onExpand,
//                             style: IconButton.styleFrom(
//                               backgroundColor: epicBlue,
//                               foregroundColor: Colors.white,
//                               padding: EdgeInsets.zero,
//                               minimumSize: Size.zero,
//                               tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                             ),
//                             icon: Icon(isExpanded
//                                 ? Icons.expand_less
//                                 : Icons.expand_more),
//                           ),
//                       ],
//                     ),
//                     SizedBox(height: 8.0.h),
//                     Divider(
//                       height: 0,
//                       color: Colors.grey.shade300,
//                     ),
//                     SizedBox(height: 16.0.h),
//                     _labelRow(
//                       key: Work4MeText.dateAndTime,
//                       value: order.acceptedDate?.toMonDayAndTime ?? 'UNKNOWN',
//                     ),
//                     _labelRow(
//                       key: Work4MeText.location,
//                       value: order.city ?? 'UNKNOWN',
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           AnimatedSize(
//             duration: const Duration(milliseconds: 300),
//             child: Container(
//               child: isExpanded
//                   ? Column(
//                       key: ValueKey<String>(order.id),
//                       children: <Widget>[
//                         SizedBox(height: 10.0.h),
//                         if (_isPending) ...[
//                           Center(child: _contactButtons()),
//                           SizedBox(height: 8.0.h),
//                           Row(
//                             children: <Widget>[
//                               Expanded(
//                                 child: _acceptButton(),
//                               ),
//                               SizedBox(width: 8.0.w),
//                               Expanded(
//                                 child: _cancelButton(),
//                               ),
//                             ],
//                           ),
//                         ] else
//                           Row(
//                             children: <Widget>[
//                               Expanded(
//                                 child: _cancelButton(),
//                               ),
//                               SizedBox(width: 8.0.w),
//                               if (status == VendorOrderStatus.onGoing)
//                                 Expanded(
//                                   child: _completeButton(),
//                                 ),
//                               if (status == VendorOrderStatus.pending)
//                                 _contactButtons(),
//                             ],
//                           ),
//                       ],
//                     )
//                   : null,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class _CollapseChild extends StatelessWidget {
  const _CollapseChild({
    required this.order,
    required this.status,
    this.onPressed,
    this.onExpand,
    this.onCall,
    this.onChat,
    this.onAccept,
    this.onCancel,
  });

  final VendorOrder order;
  final VendorOrderStatus status;
  final VoidCallback? onPressed;
  final VoidCallback? onExpand;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onAccept;
  final VoidCallback? onCancel;

  bool get _isPending => status == VendorOrderStatus.pending;

  Widget _contactButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: onCall,
          style: IconButton.styleFrom(
            backgroundColor: placeboBlueColor,
          ),
          padding: EdgeInsets.all(12.0.sp),
          icon: SvgPicture.asset(Work4MeSvgAssets.call),
        ),
        SizedBox(width: 8.0.w),
        IconButton(
          onPressed: onChat,
          padding: EdgeInsets.all(12.0.sp),
          style: IconButton.styleFrom(
            backgroundColor: placeboBlueColor,
          ),
          icon: SvgPicture.asset(Work4MeSvgAssets.chat),
        ),
      ],
    );
  }

  Widget _acceptButton() {
    return CustomFilledButton(
      text: Work4MeText.acceptOrder,
      onPressed: onAccept,
      backgroundColor: acceptBtnBGColor,
      foregroundColor: acceptBtnFGColor,
      showBorder: false,
    );
  }

  Widget _cancelButton() {
    return CustomFilledButton(
      text: Work4MeText.cancelOrder,
      onPressed: onCancel,
      backgroundColor: cancelBtnBGColor,
      foregroundColor: cancelBtnFGColor,
      showBorder: false,
    );
  }

  Widget _completeButton() {
    return CustomFilledButton(
      text: Work4MeText.acceptOrder,
      onPressed: onAccept,
      backgroundColor: acceptBtnBGColor,
      foregroundColor: acceptBtnFGColor,
      showBorder: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey<String>(order.id),
      children: <Widget>[
        SizedBox(height: 10.0.h),
        if (_isPending) ...[
          Center(child: _contactButtons()),
          SizedBox(height: 8.0.h),
          Row(
            children: <Widget>[
              Expanded(
                child: _acceptButton(),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: _cancelButton(),
              ),
            ],
          ),
        ] else
          Row(
            children: <Widget>[
              Expanded(
                child: _cancelButton(),
              ),
              SizedBox(width: 8.0.w),
              if (status == VendorOrderStatus.onGoing)
                Expanded(
                  child: _completeButton(),
                ),
              if (status == VendorOrderStatus.pending) _contactButtons(),
            ],
          ),
      ],
    );
  }
}

// class _CollapseChild extends StatelessWidget {
//   const _CollapseChild({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedSize(
//       duration: const Duration(milliseconds: 300),
//       child: Container(
//         child: isExpanded
//             ? Column(
//           key: ValueKey<String>(order.id),
//           children: <Widget>[
//             SizedBox(height: 10.0.h),
//             if (_isPending) ...[
//               Center(child: _contactButtons()),
//               SizedBox(height: 8.0.h),
//               Row(
//                 children: <Widget>[
//                   Expanded(
//                     child: _acceptButton(),
//                   ),
//                   SizedBox(width: 8.0.w),
//                   Expanded(
//                     child: _cancelButton(),
//                   ),
//                 ],
//               ),
//             ] else
//               Row(
//                 children: <Widget>[
//                   Expanded(
//                     child: _cancelButton(),
//                   ),
//                   SizedBox(width: 8.0.w),
//                   if (status == VendorOrderStatus.onGoing)
//                     Expanded(
//                       child: _completeButton(),
//                     ),
//                   if (status == VendorOrderStatus.pending)
//                     _contactButtons(),
//                 ],
//               ),
//           ],
//         )
//             : null,
//       ),
//     );
//   }
// }
