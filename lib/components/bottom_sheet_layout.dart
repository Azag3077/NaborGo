import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../routers/app_routes.dart';
import 'buttons.dart';
import 'spinner.dart';

class BottomSheetLayout extends StatelessWidget {
  const BottomSheetLayout({
    super.key,
    this.title,
    this.content,
    this.constraints,
    this.titleStyle,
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
    this.showCancelButton = false,
    this.secBtnBgColor,
    this.useScrollView = true,
  });

  final String? title;
  final Widget? content;
  final TextStyle? titleStyle;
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
  final bool useScrollView;

  @override
  Widget build(BuildContext context) {
    final child = Column(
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
          )
        else
          24.0.verticalSpace,
        if (title != null)
          Center(
            child: Padding(
              padding: titlePadding ?? EdgeInsets.symmetric(horizontal: 20.0.w),
              child: Text(
                title!,
                style: titleStyle ??
                    TextStyle(
                      color: const Color(0xFF0E0E0E),
                      fontWeight: FontWeight.w600,
                      fontSize: 32.0.spMin,
                    ),
              ),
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
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: BlurryBackground(
          child: Container(
            constraints: constraints ??
                BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .73,
                ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28.0.r),
              ),
            ),
            child: useScrollView
                ? SingleChildScrollView(
                    child: child,
                  )
                : child,
          ),
        ),
      ),
    );
  }
}
