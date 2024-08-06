import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class KYCBottomSheet extends StatelessWidget {
  const KYCBottomSheet({
    super.key,
    required this.onTakeAPicture,
    required this.onUpload,
  });

  final VoidCallback onTakeAPicture;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return BottomSheetLayout(
      constraints: const BoxConstraints(),
      titleContentSpace: 0,
      bottomPadding: 16.0.h,
      contentPadding: EdgeInsets.symmetric(horizontal: 24.0.w),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvgPicture.asset(Work4MeSvgAssets.camera),
          Text(
            Work4MeText.takeAPictureOrUploadPhoto,
            style: Work4MeTextStyle.body2Regular,
          ),
          SizedBox(height: 10.0.h),
        ],
      ),
      pryButtonText: Work4MeText.takeAPicture,
      onPryButton: onTakeAPicture,
      secButtonText: Work4MeText.upload,
      onSecButton: onUpload,
    );
  }
}
