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
import '../../../data/enums.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.datetime,
    required this.address,
    required this.status,
    required this.isCustomer,
    this.isExpanded = false,
    this.onPressed,
    this.onExpand,
    this.onCall,
    this.onChat,
    this.onAccept,
    this.onCancel,
    this.onComplete,
  });

  final String imageUrl;
  final String name;
  final DateTime? datetime;
  final String? address;
  final OrderStatus status;
  final bool isCustomer;
  final bool isExpanded;
  final VoidCallback? onPressed;
  final VoidCallback? onExpand;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onAccept;
  final VoidCallback? onCancel;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      elevation: 0,
      onPressed: onPressed,
      color: tileColor,
      padding: EdgeInsets.all(12.0.sp),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
      ),
      child: Row(
        children: <Widget>[
          Image.asset(ImageAssetNames.appLogo),
          SizedBox(width: 8.0.w),
          Expanded(
            child: Column(
              spacing: 6.0.h,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: Work4MeTextStyle.body2SemiBold
                                .copyWith(fontSize: 18.0.sp),
                          ),
                          Row(
                            spacing: 8.0.w,
                            children: <Widget>[
                              ImageLoader(
                                imageUrl,
                                fit: BoxFit.cover,
                                width: 20.0.w,
                                height: 20.0.w,
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20.0.w),
                                ),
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
                        ],
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 6.0.h,
                      children: <Widget>[
                        Text(
                          '₦20,000',
                          style: TextStyle(
                            color: epicBlue,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.0.w,
                            vertical: 3.0.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20.0.r),
                          ),
                          child: Text(
                            'Done',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.normal,
                              fontSize: 12.0.sp,
                            ),
                          ),
                        ),
                      ],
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
        ],
      ),
    );
  }
}

class OrderCardOld extends StatelessWidget {
  const OrderCardOld({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.datetime,
    required this.address,
    required this.status,
    required this.isCustomer,
    this.isExpanded = false,
    this.onPressed,
    this.onExpand,
    this.onCall,
    this.onChat,
    this.onAccept,
    this.onCancel,
    this.onComplete,
  });

  final String imageUrl;
  final String name;
  final DateTime? datetime;
  final String? address;
  final OrderStatus status;
  final bool isCustomer;
  final bool isExpanded;
  final VoidCallback? onPressed;
  final VoidCallback? onExpand;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onAccept;
  final VoidCallback? onCancel;
  final VoidCallback? onComplete;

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
                imageUrl,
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
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: Work4MeTextStyle.body2SemiBold
                                .copyWith(fontSize: 18.0.sp),
                          ),
                        ),
                        SizedBox(width: 12.0.w),
                        if (status.isCompleted)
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
                      value: datetime?.toMonDayAndTime ?? 'UNKNOWN',
                    ),
                    _labelRow(
                      key: Work4MeText.location,
                      value: address ?? 'UNKNOWN',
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
                  ? _ExpansionContent(
                      status: status,
                      isCustomer: isCustomer,
                      onCall: onCall,
                      onChat: onChat,
                      onAccept: onAccept,
                      onCancel: onCancel,
                      onComplete: onComplete,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpansionContent extends StatelessWidget {
  const _ExpansionContent({
    required this.status,
    required this.isCustomer,
    this.onCall,
    this.onChat,
    this.onAccept,
    this.onCancel,
    this.onComplete,
  });

  final OrderStatus status;
  final bool isCustomer;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onAccept;
  final VoidCallback? onCancel;
  final VoidCallback? onComplete;

  Widget _cancelButton() {
    return Expanded(
      child: CustomFilledButton(
        text: Work4MeText.cancelOrder,
        onPressed: onCancel,
        backgroundColor: cancelBtnBGColor,
        foregroundColor: cancelBtnFGColor,
        showBorder: false,
      ),
    );
  }

  Widget _contactButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(height: 10.0.h),
        if (status.isPending)
          if (isCustomer)
            Row(
              children: <Widget>[
                _cancelButton(),
                SizedBox(width: 8.0.w),
                _contactButtons(),
              ],
            )
          else ...[
            _contactButtons(),
            SizedBox(height: 8.0.h),
            Row(
              children: <Widget>[
                Expanded(
                  child: CustomFilledButton(
                    text: Work4MeText.acceptOrder,
                    onPressed: onAccept,
                    backgroundColor: acceptBtnBGColor,
                    foregroundColor: acceptBtnFGColor,
                    showBorder: false,
                  ),
                ),
                SizedBox(width: 8.0.w),
                _cancelButton(),
              ],
            ),
          ]
        else if (status.isOnGoing)
          Row(
            children: <Widget>[
              _cancelButton(),
              SizedBox(width: 8.0.w),
              Expanded(
                child: CustomOutlinedButton(
                  text: Work4MeText.complete,
                  onPressed: onComplete,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
