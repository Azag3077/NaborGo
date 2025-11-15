import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/text_style_constants.dart';

bool isLoadingDialogVisible = false;

showSpinnerDialog(BuildContext context, {bool canPop = false}) async {
  isLoadingDialogVisible = true;
  try {
    await showAdaptiveDialog(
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
  } finally {
    // Ensure flag is always reset even if dialog is dismissed unexpectedly
    isLoadingDialogVisible = false;
  }
}

// Future<void> showLoadingDialog({
//   required BuildContext context,
//   required Future<void> Function(bool Function() isCanceled) request,
// }) async {
//   bool _canceled = false;
//
//   void cancel() {
//     _canceled = true;
//     Navigator.of(context, rootNavigator: true).pop(); // close dialog
//   }
//
//   // Show dialog with cancel button
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder: (_) {
//       return AlertDialog(
//         title: const Text("Loading..."),
//         actions: [
//           TextButton(
//             onPressed: cancel,
//             child: const Text("Cancel"),
//           ),
//         ],
//       );
//     },
//   );
//
//   // Run request with `isCanceled` function
//   try {
//     await request(() => _canceled);
//   } finally {
//     if (!_canceled) {
//       Navigator.of(context, rootNavigator: true).pop();
//     }
//   }
// }
//
// showLoadingDialog1({
//   required BuildContext context,
//   bool canPop = false,
//   required Future<Null> Function(bool isCanceled) request,
// }) {
//   showAdaptiveDialog(
//     context: context,
//     barrierColor: Colors.black12,
//     builder: (BuildContext context) {
//       return BlurryBackground(
//         child: SpinnerDialog(
//           canPop: canPop,
//         ),
//       );
//     },
//   );
//
//   request(false).whenComplete(() {
//     if (context.mounted) pop(context);
//   });
// }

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
  });

  final bool canPop;

  // void _onPopInvokedWithResult(bool didPop) async {
  //   if (didPop) return;
  //
  //   final context = navigatorKey.currentContext;
  //   if (context == null || !context.mounted) return;
  //
  //   pop(context); // Pop the spinner
  //   final didCancel = await _showCancelDialog(context);
  //
  //   if (!context.mounted) return;
  //
  //   /// User cancelled the request. Dismiss the alert dialog
  //   if (didCancel == true) {
  //     DioClient.cancelToken?.cancel();
  //   }
  //
  //   /// User dismissed the alert dialog. Return the spinner dialog.
  //   // else if (DioClient.cancelToken != null) {
  //   else if (didCancel == false) {
  //     showSpinnerDialog(
  //       context,
  //       canPop: canPop,
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      // onPopInvokedWithResult: (didPop, _) => _onPopInvokedWithResult(didPop),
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

// Future<bool?> _showCancelDialog(BuildContext context) async {
//   return await showDialog<bool?>(
//     context: context,
//     barrierDismissible: true,
//     builder: (_) => Azag(),
//   );
// }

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

// class Azag extends StatelessWidget {
//   const Azag({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => pop(context, false),
//       child: Material(
//         color: Colors.transparent,
//         child: GestureDetector(
//           onTap: () {},
//           child: AlertDialog(
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: <Widget>[
//                 12.0.verticalSpace,
//                 Text(
//                   'Cancel this operation?',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 20.0.spMin,
//                   ),
//                 ),
//                 18.0.verticalSpace,
//                 Text(
//                   'Are you sure you want to continue?',
//                   style: TextStyle(
//                     fontSize: 14.0.spMin,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 16.0.verticalSpace,
//                 Row(
//                   spacing: 16.0.w,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: <Widget>[
//                     Expanded(
//                       child: AppButton.plain(
//                         onPressed: () => pop(context, false),
//                         text: 'Dismiss',
//                       ),
//                     ),
//                     Expanded(
//                       child: AppButton.filledError(
//                         onPressed: () => pop(context, true),
//                         text: 'Cancel',
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
