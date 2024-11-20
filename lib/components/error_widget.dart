import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/text_style_constants.dart';
import '../core/extensions/string.dart';

class FutureErrorWidget extends StatelessWidget {
  const FutureErrorWidget({
    super.key,
    required this.error,
    required this.stackTrace,
    this.actionCallback,
    this.actionText,
  });

  final Object error;
  final StackTrace stackTrace;
  final VoidCallback? actionCallback;
  final String? actionText;

  @override
  Widget build(BuildContext context) {
    String errorTitle = 'Unknown error';
    String errorMessage = 'Oops!!! An un expected '
        'error occurred. Please try again';

    if (error is DioException) {
      errorTitle = (error as DioException).type.name.camelCaseToWords;
      errorMessage = (error as DioException).message ?? errorMessage;
    }
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.0.sp),
        child: Column(
          children: <Widget>[
            SizedBox(height: 24.0.h),
            Text(
              errorTitle,
              style: Work4MeTextStyle.subHeadLine,
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            if (actionCallback != null) ...[
              const SizedBox(height: 8.0),
              FilledButton(
                onPressed: actionCallback,
                child: Text(actionText ?? 'Retry'),
              ),
            ],
            // const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }
}
