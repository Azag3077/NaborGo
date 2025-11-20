import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../constants/color_constants.dart';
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
                Icons.schedule_rounded,
                size: 18.0.sp,
              ),
              4.0.horizontalSpace,
              Text(duration.toStr()),
            ],
          ),
          8.0.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text("Didn't get the code?"),
              SizedBox(width: 4.w),
              if (widget.isResending)
                SizedBox(
                  width: 16.w,
                  height: 16.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(epicBlue),
                  ),
                )
              else
                TextButton(
                  onPressed: widget.countdown > 0 ? null : widget.onSend,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 4.0.h),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Resend OTP',
                    style: TextStyle(
                      fontSize: 15.0.sp,
                      fontWeight: FontWeight.w600,
                      color: widget.countdown > 0
                          ? const Color(0xFF9CA3AF)
                          : const Color(0xFF066DD1),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
