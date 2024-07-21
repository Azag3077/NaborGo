import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../routers/app_routes.dart';
import 'buttons.dart';

class BottomSheetLayout extends StatelessWidget {
  const BottomSheetLayout({
    super.key,
    this.title,
    required this.content,
    this.constraints,
    this.titlePadding,
    this.contentPadding,
    this.actionPadding,
    this.titleContentSpace = 8.0,
    this.bottomPadding = 8.0,
    this.pryButtonText,
    this.secButtonText,
    this.onPryButton,
    this.onSecButton,
  });

  final String? title;
  final Widget content;
  final EdgeInsets? titlePadding;
  final EdgeInsets? contentPadding;
  final EdgeInsets? actionPadding;
  final BoxConstraints? constraints;
  final double titleContentSpace;
  final double bottomPadding;
  final String? pryButtonText;
  final String? secButtonText;
  final VoidCallback? onPryButton;
  final VoidCallback? onSecButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: constraints ??
          BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .73,
          ),
      child: Column(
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
          if (title != null)
            Padding(
              padding: titlePadding ?? EdgeInsets.symmetric(horizontal: 20.0.w),
              child: Text(
                title!,
                style: Work4MeTextStyle.h6Medium,
              ),
            ),
          SizedBox(height: titleContentSpace.h),
          Flexible(
            child: Padding(
              padding: contentPadding ?? EdgeInsets.all(8.0.sp),
              child: content,
            ),
          ),
          SizedBox(height: bottomPadding.h),
          if (pryButtonText != null)
            Padding(
              padding:
                  actionPadding ?? contentPadding ?? EdgeInsets.all(8.0.sp),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: CustomFilledButton(
                      text: pryButtonText!,
                      onPressed: onPryButton,
                    ),
                  ),
                  if (secButtonText != null) ...[
                    SizedBox(width: 12.0.w),
                    Expanded(
                      child: CustomOutlinedButton(
                        text: secButtonText!,
                        onPressed: onSecButton,
                      ),
                    ),
                  ]
                ],
              ),
            ),
          SizedBox(height: bottomPadding.h),
        ],
      ),
    );
  }
}
