import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';
import 'animated_widgets.dart';

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.label,
    this.labelText,
    this.hintText,
    this.helperText,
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
    this.contentPadding,
    this.autofillHints = const <String>[],
    this.alignLabelWithHint = false,
    this.showFixedPrefix = false,
    this.fixedPrefixText = '+234',
    this.fixedPrefixHelperText = 'Nigeria only for now',
  }) : margin = margin ?? const EdgeInsets.only(bottom: 16);
  final FocusNode? focusNode;
  final Color? borderColor;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? label;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? initialValue;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final Function(String)? onChanged;
  final EdgeInsets margin;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final EdgeInsets? contentPadding;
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
  final bool alignLabelWithHint;
  final bool showFixedPrefix;
  final String fixedPrefixText;
  final String? fixedPrefixHelperText;
  
  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  late FocusNode _internalFocusNode;
  bool _isFocused = false;
  FormFieldState<String>? _fieldState;

  @override
  void initState() {
    super.initState();
    _internalFocusNode = widget.focusNode ?? FocusNode();
    _internalFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _internalFocusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _internalFocusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    final hadFocus = _isFocused;
    setState(() {
      _isFocused = _internalFocusNode.hasFocus;
    });
    
    // Validate when focus is lost
    if (hadFocus && !_isFocused && widget.validator != null && _fieldState != null) {
      _fieldState!.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.margin.dg,
      child: FormField<String>(
        validator: widget.validator,
        initialValue: widget.controller?.text,
        builder: (FormFieldState<String> state) {
          // Store the field state for focus change validation
          _fieldState = state;
          
          // Determine icon color based on focus and error state
          final Color iconColor = state.hasError
              ? Theme.of(context).colorScheme.error
              : _isFocused
                  ? epicBlue
                  : const Color(0xFF9CA3AF);
          
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.0.r),
                  gradient: _isFocused
                      ? null
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            const Color(0xFFFAFBFC),
                          ],
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: _isFocused 
                          ? epicBlue.withOpacity(0.08)
                          : Colors.black.withOpacity(0.03),
                      blurRadius: _isFocused ? 12 : 10,
                      offset: const Offset(0, 2),
                      spreadRadius: 0,
                    ),
                    // Add a subtle inner highlight effect
                    if (!_isFocused)
                      BoxShadow(
                        color: Colors.white.withOpacity(0.5),
                        blurRadius: 1,
                        offset: const Offset(0, -0.5),
                        spreadRadius: 0,
                      ),
                  ],
                ),
                child: TextFormField(
                  initialValue: widget.initialValue,
                  focusNode: _internalFocusNode,
                  controller: widget.controller,
                  enabled: widget.enabled,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  style: Work4MeTextStyle.caption1Regular.copyWith(
                    color: black1,
                    fontWeight: FontWeight.w500,
                    fontSize: 15.0.spMin,
                  ),
                  obscureText: widget.obscureText,
                  obscuringCharacter: widget.obscuringCharacter,
                  textCapitalization: widget.textCapitalization,
                  canRequestFocus: widget.canRequestFocus,
                  autofillHints: widget.autofillHints,
                  onChanged: (value) => _onChanged(value, state),
                  onFieldSubmitted: (_) => _onSubmitted(state),
                  onTapOutside: (_) => _onTapOutside(),
                  onTap: () => _onTap(context, state),
                  maxLength: widget.maxLength,
                  maxLines: widget.maxLines,
                  minLines: widget.minLines,
                  readOnly: widget.readOnly,
                  decoration: InputDecoration(
                  alignLabelWithHint: widget.alignLabelWithHint,
                  labelText: widget.hideLabelText ? null : widget.label,
                  hintText: widget.hintText,
                  helperText: widget.helperText,
                  helperStyle: TextStyle(
                    color: const Color(0xFF6B7280),
                    fontSize: 13.0.spMin,
                    fontWeight: FontWeight.w400,
                  ),
                  labelStyle: Work4MeTextStyle.body2Regular.copyWith(
                    color: const Color(0xFF6B7280),
                    fontSize: 15.0.spMin,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                  floatingLabelStyle: Work4MeTextStyle.caption1Regular.copyWith(
                    color: epicBlue,
                    fontSize: 12.0.spMin,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                  hintStyle: Work4MeTextStyle.caption1Regular.copyWith(
                    color: const Color(0xFFB0B8C1),
                    fontWeight: FontWeight.w400,
                    fontSize: 15.0.spMin,
                    letterSpacing: 0.3,
                    height: 1.5,
                  ),
                  prefixIcon: widget.prefixIcon ??
                      (widget.showFixedPrefix
                          ? Padding(
                              padding: EdgeInsets.only(left: 10.0.w, right: 8.0.w),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10.0.r),
                                  onTap: widget.fixedPrefixHelperText == null
                                      ? null
                                      : () => _showFixedPrefixHelper(context),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.0.w,
                                      vertical: 10.0.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(10.0.r),
                                      border: Border.all(
                                        color: const Color(0xFFE5E7EB),
                                        width: 1.0.w,
                                      ),
                                    ),
                                    child: Text(
                                      widget.fixedPrefixText,
                                      style: Work4MeTextStyle.caption1Regular.copyWith(
                                        color: const Color(0xFF6B7280),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.0.spMin,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : (widget.labelIcon != null
                              ? Padding(
                                  padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeInOut,
                                    padding: EdgeInsets.all(8.0.w),
                                    decoration: BoxDecoration(
                                      color: _isFocused
                                          ? epicBlue.withOpacity(0.08)
                                          : const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(10.0.r),
                                      border: Border.all(
                                        color: _isFocused
                                            ? epicBlue.withOpacity(0.15)
                                            : Colors.transparent,
                                        width: 1.5.w,
                                      ),
                                    ),
                                    child: AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 200),
                                      child: Icon(
                                        widget.labelIcon,
                                        key: ValueKey(_isFocused),
                                        size: 20.0.sp,
                                        color: iconColor,
                                      ),
                                    ),
                                  ),
                                )
                              : null)),
                  suffixIcon: widget.suffixIcon,
                  prefixIconConstraints:
                      widget.prefixIconConstraints ??
                          BoxConstraints(minWidth: widget.showFixedPrefix ? 86.0.w : 48.0.w),
                  suffixIconConstraints: BoxConstraints(minWidth: 48.0.w),
                  contentPadding: widget.contentPadding ?? EdgeInsets.symmetric(
                    horizontal:
                        (widget.labelIcon != null || widget.showFixedPrefix) ? 0 : 18.0.w,
                    vertical: 17.0.h,
                  ),
                  filled: true,
                  fillColor: widget.enabled ? const Color(0xFFFAFBFC) : const Color(0xFFF3F4F6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0.r),
                    borderSide:
                        BorderSide(color: textFieldBorderColor, width: 1.5.w),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0.r),
                    borderSide: BorderSide(
                      color: widget.borderColor ?? const Color(0xFFD1D5DB),
                      width: 1.5.w,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0.r),
                    borderSide: BorderSide(color: epicBlue, width: 2.2.w),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0.r),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.error,
                      width: 1.5.w,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0.r),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.error,
                      width: 2.2.w,
                    ),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0.r),
                    borderSide: BorderSide(
                      color: const Color(0xFFE8EAED),
                      width: 1.5.w,
                    ),
                  ),
                ),
                ),
              ),
              CustomAnimatedSwitcher(
                value: state.hasError && state.errorText != null,
                child: Padding(
                  padding: EdgeInsets.only(top: 6.0.h, left: 4.0.w),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.error_outline,
                        size: 16.sp,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      SizedBox(width: 6.0.w),
                      Expanded(
                        child: Text(
                          state.errorText ?? '',
                          style: Work4MeTextStyle.caption2Regular.copyWith(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 13.0.spMin,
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
    widget.onTap?.call();

    if (!widget.canRequestFocus) {
      return;
    }
  }

  void _onChanged(String value, FormFieldState<String> state) {
    state.didChange(value);
    widget.onChanged?.call(value);

    // Validate on every change if there's already an error, otherwise only validate on blur
    if (state.hasError && widget.validator != null) {
      state.validate();
    }
  }

  void _onSubmitted(FormFieldState<String> state) => state.validate();

  void _onTapOutside() => FocusManager.instance.primaryFocus?.unfocus();

  void _showFixedPrefixHelper(BuildContext context) {
    final helperText = widget.fixedPrefixHelperText;
    if (helperText == null || helperText.trim().isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          backgroundColor: const Color(0xFF111827),
          margin: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 12.0.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0.r),
          ),
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Container(
                padding: EdgeInsets.all(4.0.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999.0.r),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 14.0.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Text(
                  helperText,
                  style: Work4MeTextStyle.caption1Regular.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 13.0.spMin,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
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
                    padding: EdgeInsets.only(left: 4.0.w, bottom: 8.0.h),
                    child: Row(
                      spacing: 6.0.w,
                      children: <Widget>[
                        if (labelIcon != null)
                          Icon(
                            labelIcon,
                            size: 18.0.sp,
                            color: const Color(0xFF374151),
                          ),
                        Flexible(
                          child: Text(
                            label!,
                            style: TextStyle(
                              color: const Color(0xFF374151),
                              fontWeight: FontWeight.w600,
                              fontSize: 15.0.spMin,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  constraints: BoxConstraints(minHeight: 58.0.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white,
                        const Color(0xFFFAFBFC),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14.0.r),
                    border: Border.all(
                      color: state.hasError 
                        ? Theme.of(context).colorScheme.error
                        : const Color(0xFFD1D5DB),
                      width: 1.5.w,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.5),
                        blurRadius: 1,
                        offset: const Offset(0, -0.5),
                      ),
                    ],
                  ),
                  child: MaterialButton(
                    onPressed: onPressed,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.0.w,
                      vertical: 14.0.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.0.r),
                    ),
                    elevation: 0,
                    hoverElevation: 0,
                    focusElevation: 0,
                    highlightElevation: 0,
                    child: Row(
                      spacing: 12.0.w,
                      children: <Widget>[
                        if (leading != null) leading!,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              if (text != null)
                                Text(
                                  text!,
                                  style:
                                      Work4MeTextStyle.caption1Regular.copyWith(
                                    color: black1,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15.0.spMin,
                                    letterSpacing: 0.2,
                                  ),
                                )
                              else
                                Text(
                                  hintText,
                                  style: Work4MeTextStyle.body2Regular.copyWith(
                                    fontSize: 15.0.spMin,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF9CA3AF),
                                    letterSpacing: 0.1,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onPressed != null)
                          Container(
                            padding: EdgeInsets.all(4.0.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(6.0.r),
                            ),
                            child: Icon(
                              Icons.expand_more_rounded,
                              color: const Color(0xFF6B7280),
                              size: 20.0.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (state.hasError && state.errorText != null)
                  Padding(
                    padding: EdgeInsets.only(top: 6.0.h, left: 4.0.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.error_outline,
                          size: 16.sp,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        SizedBox(width: 6.0.w),
                        Expanded(
                          child: Text(
                            state.errorText!,
                            style: Work4MeTextStyle.caption2Regular.copyWith(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 13.0.spMin,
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
