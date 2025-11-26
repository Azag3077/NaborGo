import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../utils/providers.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class ContactSupportPage extends ConsumerWidget {
  const ContactSupportPage({super.key});

  static const routeName = 'contact-support';

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userprofile = ref.watch(userProfileProvider);
    final state = ref.watch(contactSupportPageProvider);
    final notifier = ref.read(contactSupportPageProvider.notifier);

    return PopScope<bool>(
      canPop: state.canPop,
      onPopInvokedWithResult: (didPop, result) =>
          notifier.onPopInvokedWithResult(context, didPop, result),
      child: Scaffold(
        appBar: AppBar(
          elevation: 1,
          surfaceTintColor: Colors.transparent,
          title: const Text('Contact Support'),
          shadowColor: Colors.black.withValues(alpha: .4),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            children: <Widget>[
              24.0.verticalSpace,
              Center(
                child: Container(
                  padding: EdgeInsets.all(24.0.sp),
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: epicBlue.withValues(alpha: .08),
                  ),
                  child: Icon(
                    Icons.headset_mic,
                    color: epicBlue,
                    size: 48.0.sp,
                  ),
                ),
              ),
              8.0.verticalSpace,
              Center(
                child: Text(
                  'How can we help you?',
                  style: TextStyle(
                    fontSize: 18.0.spMin,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              24.0.verticalSpace,
              CustomTextFormField(
                radius: 12.0.r,
                labelIcon: Icons.subject_rounded,
                label: 'Subject',
                hintText: 'Brief description of your issue',
                textCapitalization: TextCapitalization.sentences,
                onChanged: notifier.updateSubject,
                validator: Validator.validateName,
              ),
              CustomTextFormField(
                radius: 12.0.r,
                labelIcon: Icons.message_outlined,
                label: 'Message',
                maxLines: 5,
                minLines: 4,
                alignLabelWithHint: true,
                hintText: 'Describe your issue in detail...',
                textCapitalization: TextCapitalization.sentences,
                onChanged: notifier.updateMessage,
              ),
              if (userprofile!.isGuest) ...[
                CustomTextFormField(
                  radius: 12.0.r,
                  labelIcon: Icons.contact_mail_outlined,
                  label: 'Contact Information',
                  hintText: 'Email or phone number',
                  textCapitalization: TextCapitalization.none,
                  validator: Validator.validateEmailOrPhoneNumber,
                  onChanged: notifier.updateContact,
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16.0.sp),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                  gradient: LinearGradient(
                    colors: [epicBlue, const Color(0xFF0B5AB8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: epicBlue.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => notifier.onSubmit(context, _formKey),
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      height: 56.h,
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Submit Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
