import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../components/buttons.dart';
import '../../../../components/place_holders.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/models/appointment.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.isExpanded = false,
    required this.onPressed,
    required this.onExpand,
    required this.onCall,
    required this.onChat,
    required this.onAccept,
    required this.onCancel,
  });

  final Appointment appointment;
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
                appointment.profileImgUrl,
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
                          appointment.username,
                          style: Work4MeTextStyle.body2SemiBold,
                        ),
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
                    SizedBox(height: 18.0.h),
                    _labelRow(
                      key: Work4MeText.dateAndTime,
                      value: appointment.dateTime,
                    ),
                    _labelRow(
                      key: Work4MeText.location,
                      value: appointment.location,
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
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.all(8.0.sp),
                          child: Row(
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
                          ),
                        ),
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
                            Expanded(
                              child: CustomFilledButton(
                                text: Work4MeText.cancelOrder,
                                onPressed: onCancel,
                                backgroundColor: cancelBtnBGColor,
                                foregroundColor: cancelBtnFGColor,
                                showBorder: false,
                              ),
                            ),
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
