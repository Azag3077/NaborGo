import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text.dart';
import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../data/enums.dart';
import '../../../data/network/api_services/verification_codes.dart';
import '../../../data/network/constants.dart';
import '../../../utils/validators.dart';
import '../providers/base.dart';

class PhoneDetailsView extends ConsumerWidget {
  const PhoneDetailsView(this.phone, {super.key, required this.role});

  final String? phone;
  final Role role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);
    final currentPhoneInput = state.phone ?? phone;
    final normalizedPhone = Validator.normalizeNigerianPhone(currentPhoneInput);
    final phoneMaxLength = Validator.nigerianPhoneMaxLength(currentPhoneInput);
    final canContinue = normalizedPhone != null;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 24.0.h,
        ),
        children: <Widget>[
          AutofillGroup(
            child: CustomTextFormField(
              label: 'Phone',
              hintText: '8012345678',
              showFixedPrefix: true,
              fixedPrefixText: '+234',
              keyboardType: TextInputType.phone,
              maxLength: phoneMaxLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofillHints: const [AutofillHints.telephoneNumber],
              initialValue: state.phone ?? phone,
              onChanged: notifier.onPhoneChanged,
              textInputAction: TextInputAction.next,
            ),
          ),
          24.0.verticalSpace,
          Text(
            'Send verification code via',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          12.0.verticalSpace,
          Row(
            children: [
              Expanded(
                child: _VerificationMethodOption(
                  label: 'SMS',
                  icon: Icons.sms_outlined,
                  isSelected: state.phoneVerificationMode == PhoneVerificationMode.sms,
                  onTap: () =>
                      notifier.updatePhoneVerificationMode(PhoneVerificationMode.sms),
                ),
              ),
              12.0.horizontalSpace,
              Expanded(
                child: _VerificationMethodOption(
                  label: 'WhatsApp',
                  icon: Icons.chat_outlined,
                  isSelected: state.phoneVerificationMode == PhoneVerificationMode.whatsapp,
                  onTap: () => notifier
                      .updatePhoneVerificationMode(PhoneVerificationMode.whatsapp),
                ),
              ),
            ],
          ),
          32.0.verticalSpace,
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.0.r),
              boxShadow: [
                BoxShadow(
                  color: !canContinue
                      ? Colors.transparent
                      : const Color(0xFF066DD1).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: !canContinue
                  ? null
                  : () {
                      notifier.onPhoneChanged(normalizedPhone!);
                      notifier.onSendVerification(context, false, true);
                    },
              style: FilledButton.styleFrom(
                padding:
                    EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 24.0.w),
                disabledForegroundColor: Colors.white,
                backgroundColor: const Color(0xFF066DD1),
                disabledBackgroundColor: const Color(0xFF8BB7F9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: state.isLoading
                  ? SizedBox(
                      height: 20.0.h,
                      width: 20.0.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(width: 8.0.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20.0.sp,
                        ),
                      ],
                    ),
            ),
          ).animateBaseButton(),
        ],
      ),
      bottomNavigationBar: PrivacyPolicyText(
        termsUrl: role.isVendor ? vendorTermsUrl : customerTermsUrl,
      ),
    );
  }
}

class _VerificationMethodOption extends StatelessWidget {
  const _VerificationMethodOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 14.0.h, horizontal: 12.0.w),
        decoration: BoxDecoration(
          color: isSelected ? epicBlue.withOpacity(0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? epicBlue : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: isSelected ? epicBlue : Colors.grey.shade600,
            ),
            8.0.horizontalSpace,
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? epicBlue : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
