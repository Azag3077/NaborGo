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
    this.content,
    this.constraints,
    this.titlePadding,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 24.0),
    this.actionPadding = const EdgeInsets.symmetric(horizontal: 24.0),
    this.titleContentSpace = 8.0,
    this.contentActionSpace = 16.0,
    this.bottomPadding = 24.0,
    this.pryButtonText,
    this.secButtonText,
    this.onPryButton,
    this.onSecButton,
    this.fillPryButton = false,
    this.showCancelButton = true,
    this.secBtnBgColor,
  });

  final String? title;
  final Widget? content;
  final EdgeInsets? titlePadding;
  final EdgeInsets contentPadding;
  final EdgeInsets actionPadding;
  final BoxConstraints? constraints;
  final double titleContentSpace;
  final double contentActionSpace;
  final double bottomPadding;
  final String? pryButtonText;
  final String? secButtonText;
  final VoidCallback? onPryButton;
  final VoidCallback? onSecButton;
  final bool fillPryButton;
  final bool showCancelButton;
  final Color? secBtnBgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: constraints ??
          BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .73,
          ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showCancelButton)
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
                padding:
                    titlePadding ?? EdgeInsets.symmetric(horizontal: 20.0.w),
                child: Text(
                  title!,
                  style: Work4MeTextStyle.h6Medium,
                ),
              ),
            SizedBox(height: titleContentSpace.h),
            Flexible(
              child: Padding(
                padding: contentPadding.dg,
                child: content,
              ),
            ),
            if (pryButtonText != null) ...[
              SizedBox(height: contentActionSpace.h),
              Padding(
                padding: actionPadding.dg,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: fillPryButton
                          ? CustomFilledButton(
                              text: pryButtonText!,
                              onPressed: onPryButton,
                            )
                          : CustomOutlinedButton(
                              text: pryButtonText!,
                              onPressed: onPryButton,
                            ),
                    ),
                    if (secButtonText != null) ...[
                      SizedBox(width: 12.0.w),
                      Expanded(
                        child: secBtnBgColor == null
                            ? CustomOutlinedButton(
                                text: secButtonText!,
                                onPressed: onSecButton,
                              )
                            : CustomFilledButton(
                                text: secButtonText!,
                                onPressed: onSecButton,
                                backgroundColor: secBtnBgColor,
                              ),
                      ),
                    ]
                  ],
                ),
              )
            ],
            SizedBox(height: bottomPadding.h),
          ],
        ),
      ),
    );
  }
}
