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
    final dimension = 54.0.w;
    final spacing = 10.0.w;
    final duration = Duration(seconds: widget.countdown);

    return Column(
      children: <Widget>[
        Stack(
            children: <Widget>[
              Row(
                spacing: spacing,
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  final hasValue = widget.code.length > index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: dimension,
                    height: dimension,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.0.r),
                      color: Colors.white,
                      border: Border.all(
                        color: hasValue
                            ? const Color(0xFF066DD1)
                            : const Color(0xFFE5E7EB),
                        width: hasValue ? 2 : 1.5,
                      ),
                      boxShadow: hasValue
                          ? [
                              BoxShadow(
                                offset: Offset(0, 4.0.h),
                                blurRadius: 8,
                                color: const Color(0xFF066DD1).withOpacity(0.15),
                              )
                            ]
                          : [
                              BoxShadow(
                                offset: Offset(0, 2.0.h),
                                blurRadius: 4,
                                color: Colors.black.withOpacity(0.05),
                              )
                            ],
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
                  textStyle: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1D1D1D),
                  ),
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
        20.0.verticalSpace,
        // Timer
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.schedule_rounded,
              size: 16.0.sp,
              color: widget.countdown > 0
                  ? const Color(0xFF066DD1)
                  : const Color(0xFF9CA3AF),
            ),
            6.0.horizontalSpace,
            Text(
              duration.toStr(),
              style: TextStyle(
                fontSize: 14.0.sp,
                fontWeight: FontWeight.w500,
                color: widget.countdown > 0
                    ? const Color(0xFF066DD1)
                    : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
        8.0.verticalSpace,
        // Resend button
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Didn't receive the code?",
              style: TextStyle(
                fontSize: 13.0.sp,
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(width: 4.w),
            if (widget.isResending)
              SizedBox(
                width: 14.w,
                height: 14.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(epicBlue),
                ),
              )
            else
              TextButton(
                onPressed: widget.countdown > 0 ? null : widget.onSend,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 6.0.w, vertical: 2.0.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Resend',
                  style: TextStyle(
                    fontSize: 13.0.sp,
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
    );
  }
}
