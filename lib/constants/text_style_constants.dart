import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'asset_path.dart';

abstract class Work4MeTextStyle {
  static TextStyle get caption1Medium => TextStyle(
        color: const Color(0xFF1D1D1E),
        fontSize: 14.0.spMin,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get caption1Regular => TextStyle(
        color: const Color(0XFF595959),
        fontSize: 14.spMin,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get caption2Regular => TextStyle(
        color: const Color(0XFF717171),
        fontSize: 12.spMin,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get caption2Medium =>
      caption2Regular.copyWith(color: const Color(0XFF878787));

  static TextStyle get body2Regular => TextStyle(
        color: const Color(0XFF717171),
        fontSize: 16.spMin,
      );

  static TextStyle get body3Regular => TextStyle(
        color: const Color(0XFF717171),
        fontSize: 14.spMin,
      );

  static TextStyle get body2Medium => TextStyle(
        color: const Color(0XFF1F1F1F),
        fontSize: 15.spMin,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get body2SemiBold => body2Medium.copyWith(
        fontWeight: FontWeight.w500,
        color: const Color(0XFF202020),
      );

  static TextStyle get h6Regular => TextStyle(
        color: const Color(0XFF1F1F1F),
        fontSize: 32.spMin,
        fontWeight: FontWeight.w600,
        fontFamily: Work4MeAssetsPath.work4MeFont,
      );

  static TextStyle get h6Medium => TextStyle(
        color: const Color(0XFF1B1B1B),
        fontSize: 24.spMin,
        fontWeight: FontWeight.w500,
        fontFamily: Work4MeAssetsPath.work4MeFont,
      );

  static TextStyle get h6SemiBold => TextStyle(
        color: const Color(0XFF1F1F1F),
        fontSize: 24.spMin,
        fontWeight: FontWeight.w500,
        fontFamily: Work4MeAssetsPath.work4MeFont,
      );

  static TextStyle get subHeadLine => TextStyle(
        color: const Color(0XFF4A4A4A),
        fontSize: 20.0.spMin,
        fontWeight: FontWeight.bold,
        fontFamily: Work4MeAssetsPath.work4MeFont,
      );

  static TextStyle get homeHeader => TextStyle(
      fontSize: 15.0.spMin,
      fontWeight: FontWeight.w500,
      color: Colors.grey.shade700);

  static TextStyle get postFooterAction => TextStyle(
        fontSize: 13.spMin,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get distanceTimeAgo => TextStyle(
      fontSize: 12.0.spMin,
      fontWeight: FontWeight.w500,
      color: Colors.grey.shade600);

  static TextStyle get userName => TextStyle(
      fontSize: 15.0.spMin,
      color: Colors.black,
      letterSpacing: 0,
      fontWeight: FontWeight.w600);

  static TextStyle get postTitle => TextStyle(
      letterSpacing: 0,
      fontSize: 14.0.spMin,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF272727));

  static TextStyle get postContent => TextStyle(
      letterSpacing: 0,
      fontSize: 13.0.spMin,
      color: const Color(0xFF272727),
      height: 1.4.h,
      fontWeight: FontWeight.w400);

  static TextStyle get hint => TextStyle(
      fontSize: 14.0.spMin,
      fontWeight: FontWeight.w500,
      color: const Color(0xFF676767));
}
