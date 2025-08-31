import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/asset_path.dart';
import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/text_style_constants.dart';
import 'dialog.dart';

showSpinnerDialog(BuildContext context, {bool canPop = false}) {
  showAdaptiveDialog(
    context: context,
    barrierColor: Colors.black12,
    builder: (BuildContext context) {
      return BlurryBackground(
        child: SpinnerDialog(
          canPop: canPop,
        ),
      );
    },
  );
}

showSuccessDialog({
  required BuildContext context,
  String? image,
  String? title,
  String? subtitle,
  Widget? child,
  required String buttonText,
  required VoidCallback buttonCallback,
}) {
  showAdaptiveDialog(
    context: context,
    barrierColor: Colors.black12,
    builder: (BuildContext context) {
      return BlurryBackground(
        child: SuccessDialog(
          image: image,
          title: title,
          subtitle: subtitle,
          buttonText: buttonText,
          buttonCallback: buttonCallback,
          child: child,
        ),
      );
    },
  );
}

class SpinnerDialog extends StatelessWidget {
  const SpinnerDialog({
    super.key,
    this.canPop = true,
    this.onCancel,
  });

  final bool canPop;
  final VoidCallback? onCancel;

  void _onPopInvokedWithResult(BuildContext context, bool didPop) async {
    // if (didPop || onCancel == null) return;
    if (didPop) return;

    // onOpen?.call(true);
    _showCancelDialog(context);
    // didCancel = await _showCancelDialog(context);
    // onOpen?.call(false);
    //
    // if (didCancel) onCancel.call();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      // canPop: false,
      onPopInvokedWithResult: (didPop, _) =>
          _onPopInvokedWithResult(context, didPop),
      child: Center(
        child: Material(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.0.sp),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircularProgressIndicator(
                  strokeWidth: 3.0.w,
                  strokeCap: StrokeCap.round,
                  backgroundColor: epicBlueSecondary,
                  color: epicBlue,
                ),
                SizedBox(height: 16.0.h),
                Text(
                  Work4MeText.pleaseWait,
                  style: Work4MeTextStyle.caption1Regular
                      .copyWith(color: epicBlue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showCancelDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) {
      return const ConfirmActionBottomSheetContent(
        icon: ImageAssetNames.trashCan,
        title: 'Discard',
        subtitle: 'Are you sure you want to discard '
            'your report? Changes made will be lost.',
        isError: true,
        pryBtnText: 'Yes, discard',
      );
    },
  );
}

class SuccessDialog extends StatelessWidget {
  const SuccessDialog({
    super.key,
    this.image,
    this.title,
    this.subtitle,
    this.child,
    required this.buttonText,
    required this.buttonCallback,
  });

  final String? image;
  final String? title;
  final String? subtitle;
  final Widget? child;
  final String buttonText;
  final VoidCallback buttonCallback;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: Colors.white,
        content: Column(
          spacing: 8.0.h,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (image != null) Image.asset(image!),
            8.0.verticalSpace,
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF2B2B2B),
                  fontWeight: FontWeight.w600,
                  fontSize: 24.0.spMin,
                  height: 28.sp / 24.sp,
                ),
              ),
              4.0.verticalSpace,
            ],
            if (subtitle != null) ...[
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black.withValues(alpha: .65),
                ),
              ),
              24.0.verticalSpace,
            ],
            if (child != null) ...[
              child!,
              24.0.verticalSpace,
            ],
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0.r),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF88B2F0),
                    offset: Offset(0, 4.0.h),
                    blurRadius: 20.0.r,
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: buttonCallback,
                style: FilledButton.styleFrom(
                  backgroundColor: epicBlue,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.symmetric(horizontal: 40.0.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                ),
                child: Text(buttonText),
              ),
            ),
            16.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class BlurryBackground extends StatelessWidget {
  const BlurryBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
          child: ColoredBox(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child,
      ],
    );
  }
}
