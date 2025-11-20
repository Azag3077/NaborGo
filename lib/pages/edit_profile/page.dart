import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../utils/validators.dart';
import '../../utils/providers.dart';
import 'provider.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  static const routeName = 'edit-profile';

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final isSecurePassword = ref.watch(editProfileNotifierProvider);
    final notifier = ref.read(editProfileNotifierProvider.notifier);

    late final String title;
    late final String label;
    late final String value;
    late final String fieldLabel;
    late final String fieldHintText;
    late final TextInputType keyboardType;
    Iterable<String>? autofillHints;
    List<TextInputFormatter>? inputFormatters;
    int? maxLength;
    late final FormFieldValidator<String> validator;

    final isEmail = ModalRoute.of(context)!.settings.arguments as bool;

    if (isEmail) {
      title = 'Edit email';
      label = 'email address';
      value = userProfile.email ?? '';
      fieldLabel = 'Email';
      fieldHintText = 'Enter ${value.isEmpty ? '' : 'new '}email address';
      autofillHints = const [AutofillHints.email];
      keyboardType = TextInputType.emailAddress;
      validator = Validator.validateEmail;
    } else {
      title = 'Edit phone number';
      label = 'phone number';
      value = userProfile.phoneNumber;
      fieldLabel = 'Phone number';
      fieldHintText = 'Enter ${value.isEmpty ? '' : 'new '}phone number';
      keyboardType = TextInputType.phone;
      maxLength = 11;
      inputFormatters = [FilteringTextInputFormatter.digitsOnly];
      validator = Validator.validatePhoneNumber;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withOpacity(0.05),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.0.sp),
          children: <Widget>[
            // Info card
            Container(
              padding: EdgeInsets.all(16.0.sp),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0.r),
                border: Border.all(
                  color: isEmail 
                      ? const Color(0xFF066DD1).withOpacity(0.1)
                      : const Color(0xFF34B233).withOpacity(0.1),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.0.sp),
                    decoration: BoxDecoration(
                      color: isEmail
                          ? const Color(0xFF066DD1).withOpacity(0.1)
                          : const Color(0xFF34B233).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.0.r),
                    ),
                    child: Icon(
                      isEmail ? Icons.email_rounded : Icons.phone_rounded,
                      color: isEmail ? const Color(0xFF066DD1) : const Color(0xFF34B233),
                      size: 24.0.sp,
                    ),
                  ),
                  SizedBox(width: 12.0.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Update your $label',
                          style: TextStyle(
                            fontSize: 15.0.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1D1D1D),
                          ),
                        ),
                        SizedBox(height: 4.0.h),
                        Text(
                          value.isNotEmpty ? 'Current: $value' : 'No $label set',
                          style: TextStyle(
                            fontSize: 13.0.sp,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.0.h),
            CustomTextFormField(
              label: fieldLabel,
              labelIcon: isEmail ? Icons.email_outlined : Icons.phone_outlined,
              hintText: fieldHintText,
              keyboardType: keyboardType,
              autofillHints: autofillHints,
              maxLength: maxLength,
              inputFormatters: inputFormatters,
              validator: validator,
              onChanged: notifier.updateText,
            ),
            CustomTextFormField(
              label: Work4MeText.currentPassword,
              labelIcon: Icons.lock_outline,
              hintText: Work4MeText.currentPasswordHintText,
              obscureText: isSecurePassword,
              onChanged: notifier.updatePassword,
              textInputAction: TextInputAction.next,
              validator: Validator.validateLoginPassword,
              margin: EdgeInsets.zero,
              suffixIcon: IconButton(
                onPressed: notifier.toggleOldPasswordTextVisibility,
                icon: isSecurePassword
                    ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                    : SvgPicture.asset(Work4MeSvgAssets.eye),
              ),
            ),
            SizedBox(height: 16.0.h),
            // Security note
            Container(
              padding: EdgeInsets.all(12.0.sp),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7EB),
                borderRadius: BorderRadius.circular(10.0.r),
                border: Border.all(
                  color: const Color(0xFFF29303).withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18.0.sp,
                    color: const Color(0xFFF29303),
                  ),
                  SizedBox(width: 10.0.w),
                  Expanded(
                    child: Text(
                      'For security, confirm your password to save changes',
                      style: TextStyle(
                        fontSize: 13.0.sp,
                        color: const Color(0xFF8B6914),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          constraints: const BoxConstraints(minHeight: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                spreadRadius: 0,
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 16.0.h),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.0.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF066DD1).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: () => notifier.onSave(context, _formKey),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 24.0.w),
                backgroundColor: const Color(0xFF066DD1),
                disabledBackgroundColor: const Color(0xFF8BB7F9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 20.0.sp,
                  ),
                  SizedBox(width: 10.0.w),
                  Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ).animateBaseButton(),
      ),
    );
  }
}
