import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.controller,
    this.keyboardType,
    this.labelText,
    this.errorText,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final String? labelText;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: validator,
      builder: (FormFieldState<String> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6.0.r),
                    border: Border.all(
                      color: state.hasError
                          ? Theme.of(context).colorScheme.error
                          : borderColor,
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    style: Work4MeTextStyle.body2Medium,
                    onChanged: (value) {
                      state.didChange(value);
                      onChanged?.call(value);
                    },
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: InputDecoration(
                      labelText: labelText,
                      labelStyle: Work4MeTextStyle.body2Regular,
                      floatingLabelStyle: Work4MeTextStyle.caption1Regular,
                      border: InputBorder.none,
                      isDense: true,
                      // errorText: null,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.sp,
                        vertical: 8.0.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (state.hasError && state.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 8.0).dg,
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.error,
                      size: 18.sp,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    SizedBox(width: 8.0.w),
                    Expanded(
                      child: Text(
                        state.errorText!,
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
