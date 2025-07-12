import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';
import 'animated_widgets.dart';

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
    this.labelIcon,
    this.focusNode,
    this.borderColor,
    this.autofillHints = const <String>[],
  }) : margin = margin ?? const EdgeInsets.only(bottom: 16);
  final FocusNode? focusNode;
  final Color? borderColor;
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
  final IconData? labelIcon;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin.dg,
      child: FormField<String>(
        validator: validator,
        initialValue: controller?.text,
        builder: (FormFieldState<String> state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (label != null)
                Padding(
                  padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
                  child: Row(
                    spacing: 4.0.w,
                    children: <Widget>[
                      if (labelIcon != null)
                        Icon(
                          labelIcon,
                          size: 16.0.sp,
                          color: Colors.grey.shade600,
                        ),
                      Flexible(
                        child: Text(
                          label!,
                          style: TextStyle(
                            fontSize: 16.0.spMin,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF545454),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              TextFormField(
                initialValue: initialValue,
                focusNode: focusNode,
                controller: controller,
                keyboardType: keyboardType,
                textInputAction: textInputAction,
                inputFormatters: inputFormatters,
                style: Work4MeTextStyle.caption1Regular.copyWith(
                  color: black1,
                  fontWeight: FontWeight.w500,
                ),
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
                decoration: InputDecoration(
                  hintText: hintText,
                  labelStyle: Work4MeTextStyle.body2Regular,
                  floatingLabelStyle: Work4MeTextStyle.caption1Regular,
                  hintStyle: Work4MeTextStyle.caption1Regular.copyWith(
                    color: const Color(0xFF676767),
                    fontWeight: FontWeight.w500,
                  ),
                  isDense: true,
                  prefixIcon: prefixIcon,
                  suffixIcon: suffixIcon,
                  prefixIconConstraints: BoxConstraints(minWidth: 48.0.w),
                  suffixIconConstraints: BoxConstraints(minWidth: 48.0.w),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.sp,
                    vertical: 12.0.sp,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius.r),
                    borderSide:
                        BorderSide(color: textFieldBorderColor, width: 1.4.w),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius.r),
                    borderSide: BorderSide(
                      color: borderColor ?? textFormFieldBorderColor,
                      width: 1.4.w,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius.r),
                    borderSide: BorderSide(color: epicBlue, width: 1.4.w),
                  ),
                ),
              ),
              CustomAnimatedSwitcher(
                value: state.hasError && state.errorText != null,
                child: Padding(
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
                          state.errorText ?? '',
                          style: Work4MeTextStyle.caption2Regular.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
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

// class CustomTextField extends StatelessWidget {
//   const CustomTextField({
//     super.key,
//     this.controller,
//     this.focusNode,
//     this.keyboardType,
//     this.textInputAction,
//     this.hintText,
//     this.errorText,
//     this.inputFormatters,
//     this.validator,
//     this.onChanged,
//     this.margin = EdgeInsets.zero,
//     this.prefixIcon,
//     this.suffixIcon,
//     this.obscureText = false,
//     this.obscuringCharacter = '*',
//     this.textCapitalization = TextCapitalization.none,
//     this.isValidated = false,
//     this.radius = 16.0,
//     this.contentPadding,
//     this.onTap,
//     this.canRequestFocus = true,
//     this.autofocus = false,
//     this.borderColor,
//     this.maxLines = 1,
//   });
//
//   final TextEditingController? controller;
//   final FocusNode? focusNode;
//   final TextInputType? keyboardType;
//   final TextInputAction? textInputAction;
//   final String? hintText;
//   final String? errorText;
//   final List<TextInputFormatter>? inputFormatters;
//   final FormFieldValidator<String>? validator;
//   final Function(String)? onChanged;
//   final EdgeInsets margin;
//   final Widget? prefixIcon;
//   final Widget? suffixIcon;
//   final bool obscureText;
//   final String obscuringCharacter;
//   final TextCapitalization textCapitalization;
//   final bool isValidated;
//   final double radius;
//   final EdgeInsets? contentPadding;
//   final VoidCallback? onTap;
//   final int? maxLines;
//   final bool canRequestFocus;
//   final bool autofocus;
//   final Color? borderColor;
//
//   void _onTapOutside() => FocusManager.instance.primaryFocus?.unfocus();
//
//   @override
//   Widget build(BuildContext context) {
//     return TextField(
//       controller: controller,
//       focusNode: focusNode,
//       keyboardType: keyboardType,
//       textInputAction: textInputAction,
//       inputFormatters: inputFormatters,
//       style: Work4MeTextStyle.body2Medium.copyWith(height: 1.1),
//       obscureText: obscureText,
//       obscuringCharacter: obscuringCharacter,
//       textCapitalization: textCapitalization,
//       canRequestFocus: canRequestFocus,
//       autofocus: autofocus,
//       onTap: onTap,
//       maxLines: maxLines,
//       onChanged: onChanged,
//       // onSubmitted: (_) => _onSubmitted(state),
//       onTapOutside: (_) => _onTapOutside(),
//       decoration: InputDecoration(
//         hintText: hintText,
//         hintStyle: Work4MeTextStyle.caption1Regular.copyWith(
//           color: textFieldBorderColor,
//         ),
//         floatingLabelStyle: Work4MeTextStyle.caption1Regular,
//         isDense: true,
//         prefixIcon: prefixIcon,
//         suffixIcon: suffixIcon,
//         prefixIconConstraints: BoxConstraints(minWidth: 48.0.w),
//         suffixIconConstraints: BoxConstraints(minWidth: 48.0.w),
//         contentPadding: contentPadding ??
//             EdgeInsets.symmetric(
//               horizontal: 16.sp,
//               vertical: 12.0.sp,
//             ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(radius.r),
//           borderSide: BorderSide(color: textFieldBorderColor, width: 1.4.w),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(radius.r),
//           borderSide: BorderSide(
//             color: borderColor ?? textFieldBorderColor,
//             width: 1.4.w,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(radius.r),
//           borderSide: BorderSide(color: epicBlue, width: 1.4.w),
//         ),
//       ),
//     );
//   }
// }

class ChevronButton extends StatelessWidget {
  const ChevronButton({
    super.key,
    this.onPressed,
    this.label,
    required this.hintText,
    this.text,
    this.validator,
    this.labelIcon,
    this.leading,
    this.margin = const EdgeInsets.only(bottom: 16),
  });

  final VoidCallback? onPressed;
  final String? label;
  final String hintText;
  final String? text;
  final IconData? labelIcon;
  final Widget? leading;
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
                    child: Row(
                      spacing: 4.0.w,
                      children: <Widget>[
                        if (labelIcon != null)
                          Icon(
                            labelIcon,
                            size: 16.0.sp,
                            color: Colors.grey.shade600,
                          ),
                        Flexible(
                          child: Text(
                            label!,
                            style: TextStyle(
                              color: const Color(0xFF1D1D1D),
                              fontWeight: FontWeight.w500,
                              fontSize: 16.0.spMin,
                            ),
                          ),
                        ),
                      ],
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
                      side: BorderSide(
                        color: textFormFieldBorderColor,
                        width: 1.4.w,
                      ),
                    ),
                    child: Row(
                      spacing: 8.0.w,
                      children: <Widget>[
                        if (leading != null) leading!,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (text != null)
                                Text(
                                  text!,
                                  style:
                                      Work4MeTextStyle.caption1Regular.copyWith(
                                    color: black1,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                              else
                                Text(
                                  hintText,
                                  style: Work4MeTextStyle.body2Regular.copyWith(
                                    fontSize: 15.0.spMin,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onPressed != null)
                          Icon(
                            Icons.expand_more,
                            color: Colors.blueGrey,
                            size: 20.0.sp,
                          ),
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

    // Format text with commas
    List<String> parts = newText.split('.');
    String formattedIntegerPart = _formatIntegerPart(parts[0]);

    // Combine the formatted integer part with the decimal part if it exists
    String formattedText = parts.length > 1
        ? '$formattedIntegerPart.${parts[1]}'
        : formattedIntegerPart;

    // Adjust the cursor position
    int insertedCommasCount = formattedIntegerPart.length - parts[0].length;
    newSelection = newSelection + insertedCommasCount;
    newSelection = newSelection.clamp(0, formattedText.length);

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: newSelection),
    );
  }

  String _formatIntegerPart(String integerPart) {
    const int groupSize = 3;
    const String delimiter = ',';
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
    this.validator,
  });

  final String labelText;
  final String hintText;
  final int? maxLength;
  final int? length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(labelText),
        CustomTextFormField(
          validator: validator,
          maxLength: maxLength,
          controller: controller,
          textCapitalization: textCapitalization,
          onChanged: onChanged,
          hintText: hintText,
          maxLines: 4,
          margin: EdgeInsets.zero,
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
                  fontSize: 12.0.spMin,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
        8.0.verticalSpace,
      ],
    );
  }
}
