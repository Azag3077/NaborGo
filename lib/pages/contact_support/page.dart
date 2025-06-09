import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/picked_image_container.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/animation.dart';
import '../../utils/validators.dart';
import '../vendor_profile/components/bottom_sheet.dart';
import '../vendor_profile/components/buttons.dart';
import 'provider.dart';

class ContactSupportPage extends ConsumerWidget {
  const ContactSupportPage({super.key});

  static const routeName = 'contact-support';

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  'How can will help you?',
                  style: TextStyle(
                    fontSize: 18.0.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              24.0.verticalSpace,
              Padding(
                padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
                child: Text.rich(
                  style: TextStyle(
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF121A2C),
                  ),
                  TextSpan(text: 'Subject ', children: <InlineSpan>[
                    TextSpan(
                      text: '(Required)',
                      style: TextStyle(
                        fontSize: 12.0.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ]),
                ),
              ),
              CustomTextFormField(
                radius: 12.0.r,
                textCapitalization: TextCapitalization.sentences,
                onChanged: notifier.updateSubject,
                validator: Validator.validateName,
              ),
              16.0.verticalSpace,
              Padding(
                padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
                child: Text(
                  'Message',
                  style: TextStyle(
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF121A2C),
                  ),
                ),
              ),
              CustomTextField(
                radius: 12.0.r,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onChanged: notifier.updateMessage,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 14.0.sp,
                ),
              ),
              24.0.verticalSpace,
              SelectionOutlinedButton<AttachMode>(
                prefixIcon: const Icon(
                  Icons.attach_file,
                  color: Color(0XFF717171),
                ),
                hintText: 'Attach images (Optional)',
                itemBuilder: (item) {
                  return Row(
                    spacing: 8.0.w,
                    children: <Widget>[
                      Icon(
                        item.isCamera
                            ? Icons.camera_alt_outlined
                            : Icons.image_outlined,
                        color: Colors.blueGrey.shade600,
                      ),
                      Flexible(
                        child: Text(
                          item.text,
                          style: TextStyle(
                            color: Colors.blueGrey.shade600,
                          ),
                        ),
                      ),
                    ],
                  );
                },
                items: AttachMode.values,
                onSelected: (mode) {
                  if (mode.isCamera) return notifier.takePicture().ignore();
                  notifier.openFilePicker();
                },
              ),
              ...state.filePaths.map((path) {
                return FileDetailsContainer(
                  image: path,
                  onRemoveImage: (img) => notifier.removeImage(img),
                );
              }),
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
                  color: borderColor,
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: EdgeInsets.fromLTRB(16.0.w, 12.0.h, 16.0.w, 16.0.h),
            child: AppButton.filled(
              onPressed: () => notifier.onSubmit(context, _formKey),
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              text: 'Submit',
            ),
          ).animateBaseButton(),
        ),
      ),
    );
  }
}
