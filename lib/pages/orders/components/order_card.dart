import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../data/enums.dart';
import '../../../screens/chat/components/profile_image.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    this.imageUrl,
    required this.name,
    required this.serviceAction,
    required this.datetime,
    required this.status,
    required this.isOnHold,
    required this.isCurrentUserCustomer,
    required this.price,
    required this.isRegularPostOrder,
    this.onPressed,
  });

  final String? imageUrl;
  final String name;
  final String serviceAction;
  final DateTime? datetime;
  final RegularOrderStatus status;
  final bool isOnHold;
  final bool isCurrentUserCustomer;
  final num? price;
  final bool isRegularPostOrder;
  final VoidCallback? onPressed;

  Widget _buildPostTypeContainer() {
    late final Color color;
    late final String text;

    if (isRegularPostOrder) {
      color = Colors.teal;
      text = 'Vendor';
    } else {
      color = epicBlue;
      text = 'Post';
    }

    return Container(
      width: 48.0.w,
      height: 48.0.w,
      margin: EdgeInsets.only(left: 4.0.w, top: 4.0.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4.0.r),
        color: color.withValues(alpha: .15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.store_outlined,
            color: color,
            size: 20.0.sp,
          ),
          Text(
            text,
            style: TextStyle(
              fontSize: 10.0.spMin,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      elevation: 0,
      highlightElevation: 0,
      onPressed: onPressed,
      color: tileColor,
      padding: EdgeInsets.symmetric(vertical: 4.0.h, horizontal: 8.0.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      child: Row(
        spacing: 8.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildPostTypeContainer(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  spacing: 8.0.w,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        serviceAction,
                        overflow: TextOverflow.ellipsis,
                        style: Work4MeTextStyle.body2SemiBold.copyWith(
                          fontSize: 18.0.spMin,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!status.isCancelled)
                      Text(
                        price == null ? 'Price not set' : price!.toPrice(),
                        style: TextStyle(
                          color: epicBlue,
                          fontSize: 14.0.spMin,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        spacing: 2.0.h,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            spacing: 4.0.w,
                            children: <Widget>[
                              ProfileImage(
                                imageUrl: imageUrl,
                                dimension: 24.0.w,
                              ),
                              Expanded(
                                child: Text(
                                  '${isCurrentUserCustomer ? 'Vendor' : 'Customer'}'
                                  ': ${name.split(' ').first}',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.0.spMin,
                                    fontWeight: FontWeight.normal,
                                    color: const Color(0xFF222222),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            datetime?.toDateAndTime.replaceAll(' - ', '\n') ??
                                'UNKNOWN',
                            style: TextStyle(
                              fontSize: 12.0.spMin,
                              fontWeight: FontWeight.normal,
                              color: const Color(0xFF848484),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(bottom: 4.0.h, right: 4.0.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.0.w,
                        vertical: 2.0.h,
                      ),
                      decoration: BoxDecoration(
                        color: isOnHold
                            ? Colors.amber.shade800
                            : Colors.primaries[status.index + 3],
                        borderRadius: BorderRadius.circular(5.0.r),
                      ),
                      child: Text(
                        isOnHold ? 'On Hold' : status.text,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontSize: 12.0.spMin,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
