import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../data/enums.dart';
import '../../chat/components/profile_image.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    this.imageUrl,
    required this.name,
    required this.serviceAction,
    required this.datetime,
    required this.status,
    required this.price,
    required this.isCustomer,
    this.onPressed,
  });

  final String? imageUrl;
  final String name;
  final String serviceAction;
  final DateTime? datetime;
  final RegularOrderStatus status;
  final num? price;
  final bool isCustomer;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      elevation: 0,
      highlightElevation: 0,
      onPressed: onPressed,
      color: tileColor,
      padding: EdgeInsets.symmetric(vertical: 4.0.h, horizontal: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      child: Row(
        spacing: 8.0,
        children: <Widget>[
          Image.asset(ImageAssetNames.appLogo),
          Expanded(
            child: Column(
              spacing: 6.0.h,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  serviceAction,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: Work4MeTextStyle.body2SemiBold
                      .copyWith(fontSize: 18.0.sp),
                ),
                Row(
                  spacing: 8.0.w,
                  children: <Widget>[
                    ProfileImage(
                      imageUrl: imageUrl,
                      dimension: 40.0.w,
                    ),
                    Expanded(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF222222),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  datetime?.toDateAndTime ?? 'UNKNOWN',
                  style: TextStyle(
                    fontSize: 12.0.sp,
                    fontWeight: FontWeight.normal,
                    color: const Color(0xFF848484),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 6.0.h,
            children: <Widget>[
              Text(
                price == null ? 'Price not set' : price!.toPrice(),
                style: TextStyle(
                  color: epicBlue,
                  fontSize: 14.0.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                margin:
                EdgeInsets.only(bottom: 4.0.h, right: 4.0.w),
                padding: EdgeInsets.symmetric(
                  horizontal: 8.0.w,
                  vertical: 2.0.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.primaries[status.index + 3],
                  borderRadius: BorderRadius.circular(5.0.r),
                ),
                child: Text(
                  status.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    fontSize: 12.0.sp,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
