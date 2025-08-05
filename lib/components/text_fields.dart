import 'dart:math';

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
    this.enabled = true,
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
  final bool enabled;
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
                enabled: enabled,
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
  const NumberInputFormatter({this.prefix = ''});

  final String prefix;

  num original(String value) =>
      num.tryParse(value.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text.replaceFirst(prefix, '');
    final oldText = oldValue.text.replaceFirst(prefix, '');

    if (newText.isEmpty) return const TextEditingValue(text: '');

    if (newText == '.') {
      return TextEditingValue(
        text: '${prefix}0.00',
        selection: TextSelection.collapsed(offset: 2 + prefix.length),
      );
    }

    final value = newText.replaceAll(',', '');
    if (num.tryParse(value) == null) {
      HapticFeedback.vibrate();
      return oldValue;
    }

    String text = newText.replaceAll(RegExp(r'[^\d.]'), '');
    //
    // int newSelection = newValue.selection.start;
    // print([[newValue.text.length], newSelection, text.length, newSelection > text.length, newValue.selection.start]);

    int newSelection = newValue.selection.start;

    // Remove trailing 0 if any exists.
    if (text.endsWith('.')) {
      if (oldText.contains('.')) {
        final l = text.length;
        text = text.substring(0, l - 1);
      } else {
        text = '${text}0';
        newSelection--;
      }
    }

    // print(newValue.text);
    // // Handle the case where range.start is out of bounds
    // if (newSelection > newValue.text.length) {
    //   newSelection = newValue.text.length;
    // }

    // Handle the case where range.start is out of bounds

    if (!newValue.text.startsWith(prefix)) newSelection++;
    if (newSelection > newText.length + 1) {
      newSelection = newText.length + 1;
    }

    // Format text with commas
    final parts = text.split('.');
    final p1 = int.tryParse(parts.first);
    String formattedIntegerPart = _formatIntegerPart(p1 ?? 0);

    // Combine the formatted integer part with the decimal part if it exists
    String formattedText = parts.length > 1
        ? '$formattedIntegerPart.${parts[1]}'
        : formattedIntegerPart;

    // Combine the prefix
    formattedText = '$prefix$formattedText';

    // Adjust the cursor position
    // int insertedCommasCount = formattedIntegerPart.length - parts[0].length;
    int insertedCommasCount = 1;
    newSelection = newSelection + insertedCommasCount;
    newSelection = newSelection.clamp(prefix.length, formattedText.length);

    if (newSelection == 0) newSelection++;

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: newSelection),
    );
  }

  String _formatIntegerPart(int n) {
    const int groupSize = 3;
    const String delimiter = ',';
    String result = '';
    int count = 0;

    for (int i = n.toString().length - 1; i >= 0; i--) {
      if (count != 0 && count % groupSize == 0) {
        result = '$delimiter$result';
      }
      result = n.toString()[i] + result;
      count++;
    }

    return result;
  }
}

class NumberInputFormatter1 extends TextInputFormatter {
  const NumberInputFormatter1({this.prefix = ''});

  final String prefix;

  String original(String value) => value;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text.replaceFirst(prefix, '');
    final oldText = oldValue.text.replaceFirst(prefix, '');

    if (newText.isEmpty) return const TextEditingValue(text: '');

    if (newText == '.') {
      return TextEditingValue(
        text: '${prefix}0.0',
        selection: TextSelection.collapsed(offset: 2 + prefix.length),
      );
    }

    final value = newText.replaceAll(',', '');
    if (num.tryParse(value) == null) {
      HapticFeedback.vibrate();
      return oldValue;
    }

    String text = newText.replaceAll(RegExp(r'[^\d.]'), '');

    // Remove trailing 0 if any exists.
    if (text.endsWith('.')) {
      if (oldText.contains('.')) {
        final l = text.length;
        text = text.substring(0, l - 1);
      } else {
        text = '${text}0';
      }
    }

    // Format text with commas
    final parts = text.split('.');
    String formattedIntegerPart = _formatIntegerPart(int.parse(parts[0]));

    // Combine the formatted integer part with the decimal part if it exists
    String formattedText = parts.length > 1
        ? '$formattedIntegerPart.${parts[1]}'
        : formattedIntegerPart;

    // Combine the prefix
    formattedText = '$prefix$formattedText';

    final offset = min(
      formattedText.length,
      formattedText.length - (newText.length - newValue.selection.end),
    );
    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(
          offset:
              offset), // I am having problem with calculating the correct offset value.
    );
  }

  String _formatIntegerPart(int n) {
    const int groupSize = 3;
    const String delimiter = ',';
    String result = '';
    int count = 0;

    for (int i = n.toString().length - 1; i >= 0; i--) {
      if (count != 0 && count % groupSize == 0) {
        result = '$delimiter$result';
      }
      result = n.toString()[i] + result;
      count++;
    }

    return result;
  }
}

// class NumberInputFormatter extends TextInputFormatter {
//   const NumberInputFormatter({this.prefix = ''});
//
//   final String prefix;
//
//   @override
//   TextEditingValue formatEditUpdate(
//       TextEditingValue oldValue,
//       TextEditingValue newValue,
//       ) {
//     String newText = newValue.text;
//
//     // Remove prefix and commas
//     String rawText = newText.replaceFirst(prefix, '').replaceAll(',', '');
//
//     if (rawText.isEmpty) {
//       return const TextEditingValue(text: '');
//     }
//
//     // Allow only numbers and decimal
//     final onlyNumbers = RegExp(r'^\d*\.?\d*$');
//     if (!onlyNumbers.hasMatch(rawText)) {
//       HapticFeedback.vibrate();
//       return oldValue;
//     }
//
//     // Format number with commas
//     final parts = rawText.split('.');
//     final intPart = parts[0];
//     final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';
//     final formattedIntPart = _formatIntegerPart(intPart);
//
//     final formatted = '$prefix$formattedIntPart$decimalPart';
//
//     // Adjust cursor offset
//     int selectionIndex = formatted.length;
//
//     int nonFormattedCursorPosition = newValue.selection.baseOffset - prefix.length;
//     int commasBeforeCursor = _countCommas(formattedIntPart, nonFormattedCursorPosition);
//
//     selectionIndex = prefix.length + nonFormattedCursorPosition + commasBeforeCursor;
//
//     // Clamp the selectionIndex
//     if (selectionIndex > formatted.length) {
//       selectionIndex = formatted.length;
//     }
//
//     return TextEditingValue(
//       text: formatted,
//       selection: TextSelection.collapsed(offset: selectionIndex),
//     );
//   }
//
//   String _formatIntegerPart(String number) {
//     final buffer = StringBuffer();
//     for (int i = 0; i < number.length; i++) {
//       final reversedIndex = number.length - i - 1;
//       buffer.write(number[reversedIndex]);
//       if ((i + 1) % 3 == 0 && i + 1 != number.length) {
//         buffer.write(',');
//       }
//     }
//     return buffer.toString().split('').reversed.join('');
//   }
//
//   int _countCommas(String formattedIntPart, int rawCursorIndex) {
//     int digitsSeen = 0;
//     int commas = 0;
//
//     for (int i = 0; i < formattedIntPart.length; i++) {
//       if (formattedIntPart[i] == ',') {
//         commas++;
//       } else {
//         digitsSeen++;
//         if (digitsSeen >= rawCursorIndex) {
//           break;
//         }
//       }
//     }
//
//     return commas;
//   }
// }
