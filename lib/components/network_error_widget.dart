import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';
import '../data/network/api_response.dart';

class NetworkErrorWidget extends StatelessWidget {
  const NetworkErrorWidget({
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
    log(error.toString(), name: '[FUTURE ERROR]');
    log(stackTrace.toString(), name: '[STACKTRACE]');
    String title = 'Unknown error';
    String message = 'Oops!!! An un expected '
        'error occurred. Please try again';

    if (error is DioException && (error as DioException).error is ApiError) {
      final apiError = ((error as DioException).error as ApiError);
      title = apiError.title;
      message = apiError.message;
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.0.sp),
        child: Column(
          children: <Widget>[
            SizedBox(height: 24.0.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Work4MeTextStyle.subHeadLine,
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            if (actionCallback != null) ...[
              const SizedBox(height: 8.0),
              FilledButton.icon(
                onPressed: actionCallback,
                icon: const Icon(Icons.refresh),
                label: Text(actionText ?? 'Retry'),
                style: FilledButton.styleFrom(backgroundColor: epicBlue),
              ),
            ],
            // const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }
}
