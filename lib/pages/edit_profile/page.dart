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
    final state = ref.watch(editProfileNotifierProvider);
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
      label = 'edit address';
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
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.0.sp),
          children: <Widget>[
            if (value.isNotEmpty)
              CustomTextFormField(
                readOnly: true,
                label: 'Current $label',
                hintText: userProfile.email,
              ),
            CustomTextFormField(
              label: fieldLabel,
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
              hintText: Work4MeText.currentPasswordHintText,
              obscureText: state.isSecureOldPassword,
              onChanged: notifier.updatePassword,
              textInputAction: TextInputAction.next,
              validator: Validator.validateLoginPassword,
              margin: EdgeInsets.zero,
              suffixIcon: IconButton(
                onPressed: notifier.toggleOldPasswordTextVisibility,
                icon: state.isSecureOldPassword
                    ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                    : SvgPicture.asset(Work4MeSvgAssets.eye),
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
                color: borderColor,
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(16.0.w, 12.0.h, 16.0.w, 16.0.h),
          child: AppButton.filled(
            onPressed: () => notifier.onSave(context, _formKey),
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            text: 'Save',
          ),
        ).animateBaseButton(),
      ),
    );
  }
}
