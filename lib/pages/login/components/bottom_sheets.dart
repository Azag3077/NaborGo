import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/buttons.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class BiometricsBottomSheet extends StatelessWidget {
  const BiometricsBottomSheet({
    super.key,
    required this.onLater,
    required this.onEnable,
  });

  final VoidCallback onLater;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: PopScope(
        canPop: false,
        child: Padding(
          padding: EdgeInsets.all(20.0.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  Work4MeText.enableBiometrics,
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
                      text: Work4MeText.maybeLater,
                      onPressed: onLater,
                    ),
                  ),
                  SizedBox(width: 15.0.sp),
                  Expanded(
                    child: CustomFilledButton(
                      text: Work4MeText.enable,
                      onPressed: onEnable,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
