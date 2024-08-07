import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';
import '../routers/router.dart';
import 'bottom_sheet_layout.dart';

class FormFieldItemData {
  FormFieldItemData({
    required this.title,
    this.items,
    this.isDismissible = true,
    this.onSelected,
  });

  final String title;
  final List<String>? items;
  final bool isDismissible;
  final ValueChanged<String>? onSelected;
}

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
    Widget? suffixIcon,
    this.obscureText = false,
    this.obscuringCharacter = '*',
    this.textCapitalization = TextCapitalization.none,
    this.isValidated = false,
    bool readOnly = false,
    this.onTap,
    this.itemData,
    this.radius = 6.0,
    this.hideLabelText = false,
    this.canRequestFocus = true,
  })
      : margin = margin ?? const EdgeInsets.only(bottom: 16),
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
  final double radius;
  final bool hideLabelText;
  final bool canRequestFocus;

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
                            ? Theme
                            .of(context)
                            .colorScheme
                            .error
                            : textFormFieldBorderColor,
                      ),
                    ),
                    child: TextField(
                      readOnly: readOnly,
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
                      decoration: InputDecoration(
                        labelText: shouldHideLabel ? null : labelText,
                        // labelText: labelText,
                        hintText: hintText,
                        labelStyle: Work4MeTextStyle.body2Regular,
                        floatingLabelStyle: Work4MeTextStyle.caption1Regular,
                        border: InputBorder.none,
                        // border: itemData != null &&
                        //         (controller?.text.isNotEmpty ?? false)
                        //     ? OutlineInputBorder()
                        //     : InputBorder.none,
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
                        color: Theme
                            .of(context)
                            .colorScheme
                            .error,
                      ),
                      SizedBox(width: 8.0.w),
                      Expanded(
                        child: Text(
                          state.errorText!,
                          style: Work4MeTextStyle.caption2Regular.copyWith(
                            color: Theme
                                .of(context)
                                .colorScheme
                                .error,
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

    if (itemData != null) {
      showModalBottomSheet(
        context: context,
        elevation: 0,
        isDismissible: itemData!.isDismissible,
        isScrollControlled: true,
        builder: (_) {
          return TextFieldBottomSheet(
            value: controller?.text,
            itemData: itemData!,
            onSelected: (value) {
              _onSelected(value, state);
              pop(context);
              itemData?.onSelected?.call(value);
            },
          );
        },
      ).whenComplete(() {
        _onTapOutside();
      });
    }
  }

  void _onSelected(String value, FormFieldState<String> state) {
    controller?.text = value;
    _onChanged(value, state);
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
        contentPadding: contentPadding ?? EdgeInsets.symmetric(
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

class TextFieldBottomSheet extends StatelessWidget {
  const TextFieldBottomSheet({
    super.key,
    this.value,
    required this.itemData,
    required this.onSelected,
  });

  final String? value;
  final FormFieldItemData itemData;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return BottomSheetLayout(
      title: itemData.title,
      contentPadding: EdgeInsets.symmetric(horizontal: 8.0.w),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (itemData.items != null)
            if (itemData.items!.isNotEmpty) _buildItems else
              _buildNoItemLayout
          else
            _buildSpinner
        ],
      ),
    );
  }

  Widget get _buildNoItemLayout {
    return Padding(
      padding: EdgeInsets.all(50.0.sp),
      child: const Center(
        child: Text('No item to select from'),
      ),
    );
  }

  Widget get _buildSpinner {
    return Padding(
      padding: EdgeInsets.all(50.0.sp),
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
            onTap: () => onSelected(item),
            title: Text(item),
            trailing: IgnorePointer(
              child: Radio(
                value: item,
                groupValue: value,
                onChanged: (_) {},
              ),
            ),
          );
        },
      ),
    );
  }
}
