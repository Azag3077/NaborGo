import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/text_style_constants.dart';
import '../../../utils/buttons.dart';

class BiometricsBottomSheet extends StatelessWidget {
  const BiometricsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.0.sp),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Enable Biometrics',
              style: Work4MeTextStyle.h6Medium,
            ),
          ),
          SizedBox(height: 25.0.sp),
          SvgPicture.asset(Work4MeSvgAssets.biometric),
          SizedBox(height: 25.0.sp),
          Row(
            children: <Widget>[
              Expanded(
                child: CustomOutlinedButton(
                  text: 'Maybe Later',
                  onPressed: () {},
                ),
              ),
              SizedBox(width: 15.0.sp),
              Expanded(
                child: CustomFilledButton(
                  text: 'Enable',
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
