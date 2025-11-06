import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/enums.dart';
import '../constants/color_constants.dart';

/// Shows a small centered dialog with spinner and provider-specific text.
///
/// [action] defaults to 'Signing in' but can be set to 'Signing up' for
/// registration flows.
void showSigningDialog(BuildContext context, AuthType provider, {String action = 'Signing in'}) {
  final String label = '$action with ${provider.name}…';

  showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Dialog(
        elevation: 4,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        insetPadding: EdgeInsets.symmetric(horizontal: 40.0.w),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18.0.h, horizontal: 18.0.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Semantics(
                label: label,
                child: SizedBox(
                  width: 20.0.w,
                  height: 20.0.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: epicBlue,
                  ),
                ),
              ),
              SizedBox(width: 14.0.w),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
