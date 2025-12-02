import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Helper function to determine the appropriate error message
String getErrorMessage(Object? error) {
  if (error == null) return 'Connection issue. Pull down to refresh.';
  
  // Check for actual network issues
  if (error is SocketException || error is TimeoutException) {
    return 'No internet connection';
  }
  
  final errorStr = error.toString();
  
  // Network-related DioException types
  if (errorStr.contains('connectionTimeout') ||
      errorStr.contains('sendTimeout') ||
      errorStr.contains('receiveTimeout') ||
      errorStr.contains('connectionError')) {
    return 'No internet connection';
  }
  
  // Server errors or other issues
  return 'Something went wrong. Try again soon.';
}

/// A simple banner that displays at the top of a screen to show connection errors
/// Similar to Twitter/X style - minimal and auto-dismissing
class ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const ErrorBanner({
    super.key,
    this.message = 'No internet connection',
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
      ),
      child: Row(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            color: Colors.white,
            size: 16.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.spMin,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
          if (onDismiss != null) ...[
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: onDismiss,
              child: Icon(
                Icons.close_rounded,
                size: 18.sp,
                color: Colors.white70,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
