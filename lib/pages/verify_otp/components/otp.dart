import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../constants/color_constants.dart';
import '../../../core/extensions/duration.dart';
import '../../../data/network/api_services/verification_codes.dart';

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
    this.phoneVerificationMode,
    this.onSendWithMode,
    this.isEmail = false,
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
  final PhoneVerificationMode? phoneVerificationMode;
  final Function(PhoneVerificationMode)? onSendWithMode;
  final bool isEmail;

  @override
  State<VerifyOtpView> createState() => _VerifyOtpViewState();
}

class _VerifyOtpViewState extends State<VerifyOtpView> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.code);
  }

  @override
  void didUpdateWidget(VerifyOtpView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (mounted && oldWidget.code != widget.code) {
      try {
        _controller.text = widget.code;
      } catch (_) {
        // Controller might be disposed, ignore
      }
    }
  }

  @override
  void dispose() {
    try {
      _controller.dispose();
    } catch (_) {
      // Already disposed, ignore
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dimension = 56.0.w;
    final spacing = 12.0.w;

    final duration = Duration(seconds: widget.countdown);

    final textStyle =
        textTheme.bodyMedium!.copyWith(color: const Color(0xFF2B2B2B));

    return DefaultTextStyle(
      style: textStyle,
      child: Column(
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
                      color: hasValue
                          ? const Color(0xFF066DD1).withOpacity(0.08)
                          : Colors.white,
                      border: Border.all(
                        color: hasValue
                            ? const Color(0xFF066DD1)
                            : const Color(0xFFE5E7EB),
                        width: hasValue ? 2.w : 1.5.w,
                      ),
                      boxShadow: hasValue
                          ? [
                              BoxShadow(
                                color: const Color(0xFF066DD1).withOpacity(0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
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
          SizedBox(height: 32.h),
          // Timer and Resend Section
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
                width: 1.w,
              ),
            ),
            child: Column(
              children: [
                // Timer
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: widget.countdown > 0
                            ? const Color(0xFF066DD1).withOpacity(0.1)
                            : const Color(0xFFEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.schedule_rounded,
                        size: 18.0.sp,
                        color: widget.countdown > 0
                            ? const Color(0xFF066DD1)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      widget.countdown > 0
                          ? 'Code expires in ${duration.toStr()}'
                          : 'Code expired',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: widget.countdown > 0
                            ? const Color(0xFF374151)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                // Divider
                Container(
                  height: 1.h,
                  color: const Color(0xFFE5E7EB),
                ),
                SizedBox(height: 12.h),
                // Resend Section
                if (widget.isEmail || widget.onSendWithMode == null)
                  // Simple resend for email or when no method selection available
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        "Didn't receive the code?",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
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
                            'Resend Code',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: widget.countdown > 0
                                  ? const Color(0xFF9CA3AF)
                                  : const Color(0xFF066DD1),
                            ),
                          ),
                        ),
                    ],
                  )
                else
                  // Smart resend with method selection for phone
                  Column(
                    children: [
                      Text(
                        "Didn't receive the code?",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      if (widget.isResending)
                        SizedBox(
                          width: 24.w,
                          height: 24.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(epicBlue),
                          ),
                        )
                      else if (widget.countdown > 0)
                        Text(
                          'Code sent via ${widget.phoneVerificationMode == PhoneVerificationMode.sms ? "SMS" : "WhatsApp"}',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF6B7280),
                            fontStyle: FontStyle.italic,
                          ),
                        )
                      else
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _ResendMethodButton(
                              label: widget.phoneVerificationMode == PhoneVerificationMode.sms 
                                  ? 'Resend SMS' 
                                  : 'Try SMS',
                              icon: Icons.sms_outlined,
                              isPrimary: widget.phoneVerificationMode == PhoneVerificationMode.sms,
                              onTap: () => widget.onSendWithMode!(PhoneVerificationMode.sms),
                            ),
                            SizedBox(width: 12.w),
                            _ResendMethodButton(
                              label: widget.phoneVerificationMode == PhoneVerificationMode.whatsapp 
                                  ? 'Resend WhatsApp' 
                                  : 'Try WhatsApp',
                              icon: Icons.chat_outlined,
                              isPrimary: widget.phoneVerificationMode == PhoneVerificationMode.whatsapp,
                              onTap: () => widget.onSendWithMode!(PhoneVerificationMode.whatsapp),
                            ),
                          ],
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResendMethodButton extends StatelessWidget {
  const _ResendMethodButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
          decoration: BoxDecoration(
            color: isPrimary ? epicBlue : Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isPrimary ? epicBlue : const Color(0xFFD1D5DB),
              width: isPrimary ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16.sp,
                color: isPrimary ? Colors.white : epicBlue,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: isPrimary ? Colors.white : epicBlue,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
