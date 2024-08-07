import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/text_style_constants.dart';
import '../utils/validators.dart';

class TermsAndConditionLayout extends StatelessWidget {
  const TermsAndConditionLayout({
    super.key,
    this.value = false,
    this.isValidated = false,
    required this.onPressed,
    required this.onHypertextTap,
  });

  final bool value;
  final bool isValidated;
  final VoidCallback onPressed;
  final VoidCallback onHypertextTap;

  void _onPressed(FormFieldState<bool> state) {
    state.didChange(!value);
    onPressed();

    if (isValidated) {
      state.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      validator: Validator.termsAndConditions,
      initialValue: value,
      builder: (FormFieldState<bool> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            MaterialButton(
              onPressed: () => _onPressed(state),
              elevation: 0,
              highlightElevation: 0,
              padding: EdgeInsets.symmetric(vertical: 4.sp),
              color: state.hasError
                  ? Colors.red.withOpacity(.08)
                  : disabledBorderColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0.r),
              ),
              child: Row(
                children: <Widget>[
                  IgnorePointer(
                    child: Checkbox(
                      value: value,
                      onChanged: (_) {},
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0.r),
                      ),
                      activeColor: epicBlue,
                      fillColor:
                          value ? null : MaterialStateProperty.all(whiteText),
                      side: BorderSide(
                        width: 2.0.w,
                        color: borderColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: Work4MeText.readAndAgreed,
                        style: Work4MeTextStyle.caption2Regular.copyWith(
                          height: 1.5,
                        ),
                        children: <InlineSpan>[
                          TextSpan(
                            text: Work4MeText.termsConditions,
                            recognizer: TapGestureRecognizer()
                              ..onTap = onHypertextTap,
                            style: TextStyle(
                              color: epicBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
    );
  }
}
