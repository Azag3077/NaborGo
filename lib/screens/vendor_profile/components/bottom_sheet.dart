import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/buttons.dart';

class ContactBottomSheet extends StatelessWidget {
  const ContactBottomSheet({
    super.key,
    required this.onInAppCall,
    required this.onDialNumber,
  });
  final VoidCallback onInAppCall;
  final VoidCallback onDialNumber;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: 8.0.w, top: 20.0.h),
          child: IconButton(
            onPressed: () => pop(context),
            icon: Icon(
              Icons.cancel_outlined,
              color: blackText,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                Work4MeText.callVendor,
                style: Work4MeTextStyle.h6Medium,
              ),
              SizedBox(height: 24.0.h),
              Row(
                children: <Widget>[
                  Expanded(
                    child: CustomOutlinedButton(
                      text: Work4MeText.inAppCall,
                      onPressed: onInAppCall,
                    ),
                  ),
                  SizedBox(width: 16.0.w),
                  Expanded(
                    child: CustomOutlinedButton(
                      text: Work4MeText.dialNumber,
                      onPressed: onDialNumber,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
        SizedBox(height: 20.0.h),
      ],
    );
  }
}
