import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';
import '../routers/router.dart';

class FormFieldItemData {
  FormFieldItemData({
    required this.title,
    this.items,
  });
  final String title;
  final List<String>? items;
}

class CustomTextFormField extends StatefulWidget {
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
    Widget? suffixIcon,
    this.obscureText = false,
    this.obscuringCharacter = '*',
    this.textCapitalization = TextCapitalization.none,
    this.isValidated = false,
    bool readOnly = false,
    this.onTap,
    this.itemData,
  })  : margin = margin ?? const EdgeInsets.only(bottom: 16),
        readOnly = itemData != null ? true : readOnly,
        suffixIcon = suffixIcon ??
            (itemData == null ? null : const Icon(Icons.expand_more));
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
  final bool readOnly;
  final GestureTapCallback? onTap;
  final FormFieldItemData? itemData;

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _isValidated = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.margin.dg,
      child: FormField<String>(
        validator: widget.validator,
        initialValue: widget.controller?.text,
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
                      readOnly: widget.readOnly,
                      controller: widget.controller,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      inputFormatters: widget.inputFormatters,
                      style: Work4MeTextStyle.body2Medium,
                      obscureText: widget.obscureText,
                      obscuringCharacter: widget.obscuringCharacter,
                      textCapitalization: widget.textCapitalization,
                      onChanged: (value) => _onChanged(value, state),
                      onSubmitted: (_) => _onSubmitted(state),
                      onTapOutside: (_) => _onTapOutside(),
                      onTap: () => _onTap(state),
                      decoration: InputDecoration(
                        labelText: widget.labelText,
                        hintText: widget.hintText,
                        labelStyle: Work4MeTextStyle.body2Regular,
                        floatingLabelStyle: Work4MeTextStyle.caption1Regular,
                        border: InputBorder.none,
                        isDense: true,
                        suffixIcon: widget.suffixIcon,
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
      ),
    );
  }

  void _onTap(FormFieldState<String> state) {
    widget.onTap?.call();

    if (widget.itemData != null) {
      showModalBottomSheet(
        context: context,
        elevation: 0,
        builder: _buildBottomSheet,
      ).then((value) {
        _onTapOutside();
        if (value != null) {
          _onSelected(value, state);
        }
      });
    }
  }

  Widget _buildBottomSheet(BuildContext context) {
    return Azag(
      itemData: widget.itemData!,
    );
  }

  void _onSelected(String value, FormFieldState<String> state) {
    widget.controller?.text = value;
    _onChanged(value, state);
  }

  void _onChanged(String value, FormFieldState<String> state) {
    state.didChange(value);
    widget.onChanged?.call(value);

    if (_isValidated || widget.isValidated) {
      state.validate();
    }
  }

  void _onSubmitted(FormFieldState<String> state) {
    state.validate();
    _isValidated = true;
  }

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
      // onChanged: (value) => _onChanged(value, state),
      // onSubmitted: (_) => _onSubmitted(state),
      // onTapOutside: (_) => _onTapOutside(),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: Work4MeTextStyle.caption1Regular.copyWith(
          color: whiteText,
        ),
        floatingLabelStyle: Work4MeTextStyle.caption1Regular,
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
          borderSide: BorderSide(
            color: whiteText,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: whiteText,
          ),
        ),
      ),
    );
  }
}

class Azag extends StatelessWidget {
  const Azag({
    super.key,
    required this.itemData,
  });
  final FormFieldItemData itemData;

  final double _minHeight = 300;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minHeight: _minHeight.h,
        minWidth: double.infinity,
      ),
      padding: const EdgeInsets.all(16.0).dg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            itemData.title,
            style: Work4MeTextStyle.h6Medium,
          ),
          if (itemData.items != null)
            if (itemData.items!.isNotEmpty) _buildItems else _buildNoItemLayout
          else
            _buildSpinner,
        ],
      ),
    );
  }

  Widget get _buildNoItemLayout {
    return SizedBox(
      height: _minHeight.h,
      child: const Center(
        child: Text('No item to select from'),
      ),
    );
  }

  Widget get _buildSpinner {
    return SizedBox(
      height: _minHeight.h,
      child: Center(
        child: CircularProgressIndicator(
          backgroundColor: epicBlue,
          color: epicBlueSecondary,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Widget get _buildItems {
    return Flexible(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: itemData.items!.length,
        itemBuilder: (BuildContext context, int index) {
          final item = itemData.items!.elementAt(index);
          return ListTile(
            onTap: () => pop(context, item),
            title: Text(item),
          );
        },
      ),
    );
  }
}
