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
    this.label,
    this.labelText,
    this.hintText,
    this.initialValue,
    this.errorText,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    EdgeInsets? margin,
    this.suffixIcon,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.obscureText = false,
    this.obscuringCharacter = '*',
    this.textCapitalization = TextCapitalization.none,
    this.isValidated = false,
    this.readOnly = false,
    this.onTap,
    this.radius = 6.0,
    this.hideLabelText = false,
    this.canRequestFocus = true,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.autofillHints = const <String>[],
  }) : margin = margin ?? const EdgeInsets.only(bottom: 16);
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? label;
  final String? labelText;
  final String? hintText;
  final String? initialValue;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final Function(String)? onChanged;
  final EdgeInsets margin;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final bool obscureText;
  final bool readOnly;
  final String obscuringCharacter;
  final TextCapitalization textCapitalization;
  final bool isValidated;
  final GestureTapCallback? onTap;
  final double radius;
  final bool hideLabelText;
  final bool canRequestFocus;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;
  final List<String> autofillHints;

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
              if (label != null)
                Padding(
                  padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
                  child: Text(
                    label!,
                    style: TextStyle(
                      fontSize: 16.0.sp,
                      color: const Color(0xFF121A2C),
                    ),
                  ),
                ),
              Container(
                padding: shouldHideLabel ? EdgeInsets.only(top: 3.h) : null,
                decoration: BoxDecoration(
                  color: readOnly ? tileColor : null,
                  borderRadius: BorderRadius.circular(radius.r),
                  border: readOnly
                      ? null
                      : Border.all(
                          color: state.hasError
                              ? Theme.of(context).colorScheme.error
                              : textFormFieldBorderColor,
                        ),
                ),
                child: TextFormField(
                  initialValue: initialValue,
                  controller: controller,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  inputFormatters: inputFormatters,
                  style: Work4MeTextStyle.body2Medium,
                  obscureText: obscureText,
                  obscuringCharacter: obscuringCharacter,
                  textCapitalization: textCapitalization,
                  canRequestFocus: canRequestFocus,
                  autofillHints: autofillHints,
                  onChanged: (value) => _onChanged(value, state),
                  onFieldSubmitted: (_) => _onSubmitted(state),
                  onTapOutside: (_) => _onTapOutside(),
                  onTap: () => _onTap(context, state),
                  maxLength: maxLength,
                  maxLines: maxLines,
                  minLines: minLines,
                  readOnly: readOnly,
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
                    prefixIcon: prefixIcon,
                    prefixIconConstraints: prefixIconConstraints,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: labelText == null ? 12.0.h : 6.0.h,
                    ),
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
    this.focusNode,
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
    this.borderColor,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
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
  final Color? borderColor;

  void _onTapOutside() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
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
      onChanged: onChanged,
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
          borderSide: BorderSide(
            color: borderColor ?? textFieldBorderColor,
            width: 1.4.w,
          ),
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
    this.label,
    required this.hintText,
    this.text,
    this.validator,
    this.margin = const EdgeInsets.only(bottom: 16),
  });

  final VoidCallback onPressed;
  final String? label;
  final String hintText;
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (label != null)
                  Padding(
                    padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
                    child: Text(
                      label!,
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        color: const Color(0xFF121A2C),
                      ),
                    ),
                  ),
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
                              if (text != null)
                                Text(
                                  text!,
                                  style: Work4MeTextStyle.body2Medium,
                                )
                              else
                                Text(
                                  hintText,
                                  style: text == null
                                      ? Work4MeTextStyle.body2Regular.copyWith(
                                          fontWeight: FontWeight.normal,
                                        )
                                      : Work4MeTextStyle.caption1Regular
                                          .copyWith(fontSize: 12.0.sp),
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

class NumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Allow only digits and at most one period
    // r'^\d*\.?\d*'
    String newText = newValue.text.replaceAll(RegExp(r'[^\d.]'), '');

    // Allow only one period
    int periodCount = newText.split('.').length - 1;
    if (periodCount > 1) {
      newText = oldValue.text;
    }

    // Handle the case where range.start is out of bounds
    int newSelection = newValue.selection.start;
    if (newSelection > newText.length) {
      newSelection = newText.length;
    }

    // Add commas as a delimiter for better readability and adjust insertion point
    AdjustedTextResult adjustedText =
        _addCommas(newText, oldValue.text, oldValue.selection);

    return TextEditingValue(
      text: adjustedText.text,
      selection: TextSelection.collapsed(offset: adjustedText.newSelection),
    );
  }

  AdjustedTextResult _addCommas(
      String newText, String oldText, TextSelection oldSelection) {
    List<String> newParts = newText.split('.');
    List<String> oldParts = oldText.split('.');

    String formattedIntegerPart = _formatIntegerPart(newParts[0]);

    int insertedCommasCount = formattedIntegerPart.length - oldParts[0].length;

    // Adjust the selection range based on the number of inserted commas
    int baseOffset = oldSelection.baseOffset + insertedCommasCount;
    int extentOffset = oldSelection.extentOffset + insertedCommasCount;

    // Ensure the selection stays within bounds
    baseOffset = baseOffset.clamp(0, formattedIntegerPart.length);
    extentOffset = extentOffset.clamp(0, formattedIntegerPart.length);

    // Combine the formatted parts
    String formattedText = formattedIntegerPart;
    if (newParts.length > 1) {
      formattedText += '.${newParts[1]}';
    }

    return AdjustedTextResult(text: formattedText, newSelection: baseOffset);
  }

  String _formatIntegerPart(String integerPart) {
    const int groupSize = 3;
    const delimiter = ',';
    String result = '';
    int count = 0;

    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count != 0 && count % groupSize == 0) {
        result = '$delimiter$result';
      }
      result = integerPart[i] + result;
      count++;
    }

    return result;
  }
}

class AdjustedTextResult {
  final String text;
  final int newSelection;

  AdjustedTextResult({required this.text, required this.newSelection});
}

class DescriptionTextField extends StatelessWidget {
  const DescriptionTextField({
    super.key,
    required this.labelText,
    required this.hintText,
    this.maxLength,
    this.controller,
    this.onChanged,
    this.length,
    this.textCapitalization = TextCapitalization.none,
    required this.onAttachment,
    required this.onCamera,
    this.validator,
  });

  final String labelText;
  final String hintText;
  final int? maxLength;
  final int? length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;
  final VoidCallback onAttachment;
  final VoidCallback onCamera;
  final FormFieldValidator<String>? validator;

  Widget _buildIcon({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.all(4.0.sp),
        foregroundColor: epicBlue,
        minimumSize: Size.zero,
        iconSize: 24.0.sp,
      ),
      icon: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(labelText),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0.r),
            border: Border.all(color: textFormFieldBorderColor),
          ),
          child: Column(
            children: <Widget>[
              TextFormField(
                maxLines: 3,
                validator: validator,
                maxLength: maxLength,
                controller: controller,
                textCapitalization: textCapitalization,
                buildCounter: (
                  _, {
                  required int currentLength,
                  required int? maxLength,
                  required bool isFocused,
                }) =>
                    null,
                onChanged: onChanged,
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: hintText,
                  contentPadding: EdgeInsets.fromLTRB(12.0.w, 8.0.h, 12.0.w, 0),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(8.0.w, 0, 8.0.w, 4.0.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    _buildIcon(
                      icon: Icons.attach_file,
                      onPressed: onAttachment,
                    ),
                    _buildIcon(
                      icon: Icons.videocam_outlined,
                      onPressed: onCamera,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.fromLTRB(0, 4.0.h, 8.0.w, 4.0.h),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${controller?.text.length ?? length}/$maxLength',
                style: TextStyle(
                  fontSize: 12.0.sp,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
