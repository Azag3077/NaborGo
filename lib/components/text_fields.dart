import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.labelText,
    this.hintText,
    this.errorText,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    EdgeInsets? margin,
    this.suffixIcon,
    this.obscureText = false,
    this.obscuringCharacter = '*',
    this.textCapitalization = TextCapitalization.none,
    this.isValidated = false,
    bool readOnly = false,
    this.onTap,
    this.radius = 6.0,
    this.hideLabelText = false,
    this.canRequestFocus = true,
    this.maxLength,
  }) : margin = margin ?? const EdgeInsets.only(bottom: 16);
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? labelText;
  final String? hintText;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final Function(String)? onChanged;
  final EdgeInsets margin;
  final Widget? suffixIcon;
  final bool obscureText;
  final String obscuringCharacter;
  final TextCapitalization textCapitalization;
  final bool isValidated;
  final GestureTapCallback? onTap;
  final double radius;
  final bool hideLabelText;
  final bool canRequestFocus;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final shouldHideLabel =
        hideLabelText && (controller?.text.isNotEmpty ?? false);
    return Padding(
      padding: margin.dg,
      child: FormField<String>(
        validator: validator,
        initialValue: controller?.text,
        builder: (FormFieldState<String> state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: shouldHideLabel ? EdgeInsets.only(top: 3.h) : null,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius.r),
                      border: Border.all(
                        color: state.hasError
                            ? Theme.of(context).colorScheme.error
                            : textFormFieldBorderColor,
                      ),
                    ),
                    child: TextField(
                      controller: controller,
                      keyboardType: keyboardType,
                      textInputAction: textInputAction,
                      inputFormatters: inputFormatters,
                      style: Work4MeTextStyle.body2Medium,
                      obscureText: obscureText,
                      obscuringCharacter: obscuringCharacter,
                      textCapitalization: textCapitalization,
                      canRequestFocus: canRequestFocus,
                      onChanged: (value) => _onChanged(value, state),
                      onSubmitted: (_) => _onSubmitted(state),
                      onTapOutside: (_) => _onTapOutside(),
                      onTap: () => _onTap(context, state),
                      maxLength: maxLength,
                      buildCounter: (
                        _, {
                        required int currentLength,
                        required int? maxLength,
                        required bool isFocused,
                      }) =>
                          null,
                      decoration: InputDecoration(
                        labelText: shouldHideLabel ? null : labelText,
                        hintText: hintText,
                        labelStyle: Work4MeTextStyle.body2Regular,
                        floatingLabelStyle: Work4MeTextStyle.caption1Regular,
                        border: InputBorder.none,
                        isDense: true,
                        suffixIcon: suffixIcon,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: labelText == null ? 12.0.h : 6.0.h,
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
      ),
    );
  }

  void _onTap(BuildContext context, FormFieldState<String> state) {
    onTap?.call();

    if (!canRequestFocus) {
      return;
    }
  }

  void _onChanged(String value, FormFieldState<String> state) {
    state.didChange(value);
    onChanged?.call(value);

    if (state.hasError) {
      state.validate();
    }
  }

  void _onSubmitted(FormFieldState<String> state) => state.validate();

  void _onTapOutside() => FocusManager.instance.primaryFocus?.unfocus();
}

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.hintText,
    this.errorText,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.margin = EdgeInsets.zero,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.obscuringCharacter = '*',
    this.textCapitalization = TextCapitalization.none,
    this.isValidated = false,
    this.radius = 16.0,
    this.contentPadding,
    this.onTap,
    this.canRequestFocus = true,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? hintText;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final Function(String)? onChanged;
  final EdgeInsets margin;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final String obscuringCharacter;
  final TextCapitalization textCapitalization;
  final bool isValidated;
  final double radius;
  final EdgeInsets? contentPadding;
  final VoidCallback? onTap;
  final bool canRequestFocus;
  final bool autofocus;

  void _onTapOutside() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      style: Work4MeTextStyle.body2Medium,
      obscureText: obscureText,
      obscuringCharacter: obscuringCharacter,
      textCapitalization: textCapitalization,
      canRequestFocus: canRequestFocus,
      autofocus: autofocus,
      onTap: onTap,
      // onChanged: (value) => _onChanged(value, state),
      // onSubmitted: (_) => _onSubmitted(state),
      onTapOutside: (_) => _onTapOutside(),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: Work4MeTextStyle.caption1Regular.copyWith(
          color: textFieldBorderColor,
        ),
        floatingLabelStyle: Work4MeTextStyle.caption1Regular,
        isDense: true,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        prefixIconConstraints: BoxConstraints(minWidth: 48.0.w),
        suffixIconConstraints: BoxConstraints(minWidth: 48.0.w),
        contentPadding: contentPadding ??
            EdgeInsets.symmetric(
              horizontal: 16.sp,
              vertical: 12.0.sp,
            ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.r),
          borderSide: BorderSide(color: textFieldBorderColor, width: 1.4.w),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.r),
          borderSide: BorderSide(color: textFieldBorderColor, width: 1.4.w),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.r),
          borderSide: BorderSide(color: epicBlue, width: 1.4.w),
        ),
      ),
    );
  }
}

class ChevronButton extends StatelessWidget {
  const ChevronButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.text,
    this.validator,
    this.margin = const EdgeInsets.only(bottom: 16),
  });

  final VoidCallback onPressed;
  final String label;
  final String? text;
  final FormFieldValidator<String>? validator;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin.dg,
      child: FormField<String>(
          validator: validator,
          initialValue: text,
          builder: (FormFieldState<String> state) {
            return Column(
              children: <Widget>[
                Container(
                  constraints: BoxConstraints(minHeight: 48.0.h),
                  child: MaterialButton(
                    onPressed: onPressed,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.0.w,
                      vertical: 8.0.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                      side: BorderSide(color: textFormFieldBorderColor),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                label,
                                style: text == null
                                    ? Work4MeTextStyle.body2Regular.copyWith(
                                        fontWeight: FontWeight.normal,
                                      )
                                    : Work4MeTextStyle.caption1Regular
                                        .copyWith(fontSize: 12.0.sp),
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 200),
                                child: text == null
                                    ? null
                                    : Text(
                                        text!,
                                        style: Work4MeTextStyle.body2Medium,
                                      ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.0.w),
                        const Icon(Icons.expand_more),
                      ],
                    ),
                  ),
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
          }),
    );
  }
}
