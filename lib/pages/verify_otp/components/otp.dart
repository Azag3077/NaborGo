import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../components/app_buttons.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../core/extensions/duration.dart';

class VerifyOtpView extends StatefulWidget {
  const VerifyOtpView({
    super.key,
    this.code = '',
    required this.provider,
    required this.countdown,
    required this.onChanged,
    required this.onCompleted,
    required this.onSend,
    this.isResending = false,
    this.isLoading = false,
    this.onSkip,
    this.buttonText,
  });

  final String code;
  final String provider;
  final int countdown;
  final bool isResending;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCompleted;
  final bool isLoading;
  final String? buttonText;
  final VoidCallback onSend;
  final VoidCallback? onSkip;

  @override
  State<VerifyOtpView> createState() => _VerifyOtpViewState();
}

class _VerifyOtpViewState extends State<VerifyOtpView> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.code;
  }

  Row _buildRow({
    required BuildContext context,
    required String text,
    required String buttonText,
    VoidCallback? onPressed,
    double spacing = 0,
    bool isResending = false,
  }) {
    const color = Color(0xFF2B2B2B);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing.w,
      children: <Widget>[
        Text(text),
        Opacity(
          opacity: onPressed == null ? .3 : 1,
          child: IntrinsicWidth(
            child: TextButton(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.0.w,
                  vertical: 4.0.h,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: isResending
                  ? SizedBox.square(
                      dimension: 14.0.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8.w,
                        color: epicBlue,
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                      ),
                    )
                  : Column(
                      children: <Widget>[
                        Text(
                          buttonText,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.0.spMin,
                            color: color,
                          ),
                        ),
                        const Divider(height: 0, color: color),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dimension = 48.0.w;
    final spacing = 16.0.w;

    final duration = Duration(seconds: widget.countdown);

    final textStyle =
        textTheme.bodyMedium!.copyWith(color: const Color(0xFF2B2B2B));

    return DefaultTextStyle(
      style: textStyle,
      child: Column(
        children: <Widget>[
          Text.rich(
            TextSpan(
              text: 'OTP code has been sent to ',
              children: <InlineSpan>[
                TextSpan(
                  text: widget.provider,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          24.0.verticalSpace,
          Stack(
            children: <Widget>[
              Row(
                spacing: spacing,
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (_) {
                  return SizedBox.square(
                    dimension: dimension,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0.r),
                        color: const Color(0xFFE6EFFE),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            offset: Offset(0, 3.0.h),
                            color: const Color(0xFF8BB7F9),
                          )
                        ],
                      ),
                    ),
                  );
                }),
              ),
              AutofillGroup(
                child: PinCodeTextField(
                  appContext: context,
                  length: 4,
                  autoFocus: true,
                  cursorColor: epicBlue,
                  keyboardType: TextInputType.number,
                  errorTextSpace: 0,
                  controller: _controller,
                  mainAxisAlignment: MainAxisAlignment.center,
                  separatorBuilder: (_, __) => spacing.horizontalSpace,
                  onChanged: widget.onChanged,
                  onCompleted: widget.onCompleted,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  pinTheme: PinTheme(
                    activeColor: Colors.transparent,
                    selectedColor: Colors.transparent,
                    inactiveColor: Colors.transparent,
                    disabledColor: Colors.transparent,
                    activeFillColor: Colors.transparent,
                    selectedFillColor: Colors.transparent,
                    inactiveFillColor: Colors.transparent,
                    errorBorderColor: Colors.transparent,
                    fieldWidth: dimension,
                    fieldHeight: dimension,
                  ),
                ),
              ),
            ],
          ),
          24.0.verticalSpace,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                CupertinoIcons.stopwatch,
                size: 18.0.sp,
              ),
              4.0.horizontalSpace,
              Text(duration.toStr()),
            ],
          ),
          8.0.verticalSpace,
          _buildRow(
            context: context,
            text: r'Didn’t get the code?',
            buttonText: 'Resend OTP',
            isResending: widget.isResending,
            onPressed: widget.countdown > 0 ? null : widget.onSend,
          ),
          if (widget.onSkip != null)
            _buildRow(
              context: context,
              text: 'Or',
              buttonText: 'Skip and verify later',
              spacing: 10.0.w,
              onPressed: widget.onSkip,
            ),
          48.0.verticalSpace,
          if (widget.buttonText != null)
            AppButton.filled(
              onPressed:
                  widget.code.length < 4 ? null : () => widget.onCompleted(''),
              isLoading: widget.isLoading,
              mainAxisSize: MainAxisSize.max,
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              text: widget.buttonText!,
            ).animateBaseButton(),
        ],
      ),
    );
  }
}
