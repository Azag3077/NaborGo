import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/string.dart';

class PasswordStrengthProgressBar extends StatelessWidget {
  const PasswordStrengthProgressBar(this.text, {super.key});

  final String text;

  Widget _buildRow({required bool checked, required String text}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0.h),
      child: Row(
        spacing: 8.0.w,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border:
                  checked ? null : Border.all(color: const Color(0xFF9D9AA4)),
            ),
            child: Icon(
              checked ? CupertinoIcons.checkmark_alt_circle_fill : null,
              size: 18.0.sp,
              color: const Color(0xFF498200),
            ),
          ),
          Text(text),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final height = 8.0.h;
            final initialValue = height / constraints.maxWidth;

            final passes = <bool>[
              text.length >= 8,
              text.hasDigit,
              text.hasSpecialCharacters,
              text.hasUppercase,
              text.hasLowercase,
            ].where((e) => e);

            const colors = <Color>[
              Color(0xFF605D67),
              Color(0xFF605D67),
              Color(0xFFD62C01),
              Color(0xFFFAAE16),
              Color(0xFF498200),
              Color(0xFF498200),
            ];

            final length = colors.length - 1;
            final value = max(initialValue, 1 / length * passes.length);

            return TweenAnimationBuilder(
              tween: Tween<double>(begin: initialValue, end: value),
              duration: const Duration(milliseconds: 500),
              builder: (_, double value, ___) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: height,
                  borderRadius: BorderRadius.circular(height / 2),
                  backgroundColor: const Color(0xFFEDECEF),
                  color: colors.elementAt(passes.length),
                );
              },
            );
          },
        ),
        14.0.verticalSpace,
        _buildRow(
          checked: text.length >= 8,
          text: '8 Characters minimum',
        ),
        _buildRow(
          checked: text.hasDigit,
          text: 'a number',
        ),
        _buildRow(
          checked: text.hasSpecialCharacters,
          text: 'a symbol',
        ),
        _buildRow(
          checked: text.hasUppercase,
          text: 'an uppercase',
        ),
        _buildRow(
          checked: text.hasLowercase,
          text: 'a lower',
        ),
      ],
    );
  }
}
