import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import r'package:top_snackbar_flutter/custom_snack_bar.dart';
import r'package:top_snackbar_flutter/top_snack_bar.dart';

import '../constants/color_constants.dart';
import '../main.dart';

enum SnackBarType { info, success, error }

void showSnackBar(
  String message, [
  SnackBarType type = SnackBarType.info,
]) {
  final overlay = navigatorKey.currentState?.overlay;

  if (overlay == null || !overlay.mounted) return;

  late final Widget child;

  switch (type) {
    case SnackBarType.info:
      child = CustomSnackBar.info(message: message);
    case SnackBarType.success:
      child = CustomSnackBar.success(message: message);
    case SnackBarType.error:
      child = CustomSnackBar.error(message: message);
  }

  showTopSnackBar(
    overlay,
    child,
    snackBarPosition: SnackBarPosition.bottom,
  );
}

void showCustomTopSnackBar({
  required String title,
  required String body,
  SnackBarType type = SnackBarType.info,
  VoidCallback? onTap,
}) {
  final overlay = navigatorKey.currentState?.overlay;
  if (overlay == null || !overlay.mounted) return;

  showTopSnackBar(
    overlay,
    Material(
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CustomSnackBar.success(
            message: '',
            backgroundColor: epicBlue,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0.w),
            child: Row(
              spacing: 8.0.w,
              children: <Widget>[
                const Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: 28,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.0.spMin,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        body,
                        style: TextStyle(
                          fontSize: 14.0.spMin,
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                ///
                if (onTap != null)
                  FilledButton(
                    onPressed: () {
                      onTap();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: Size.zero,
                      textStyle: TextStyle(fontSize: 12.0.spMin),
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.0.w,
                        vertical: 6.0.h,
                      ),
                      backgroundColor: Colors.white12,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('View'),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
