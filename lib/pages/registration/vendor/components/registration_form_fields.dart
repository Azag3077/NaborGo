import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../components/layout.dart';
import '../../../../../components/text_fields.dart';
import '../../../../../constants/asset_path.dart';
import '../../../../../constants/text_constants.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../core/extensions/string.dart';
import '../../../../../utils/validators.dart';
import '../provider_old.dart';

class RegistrationFormFields extends ConsumerWidget {
  const RegistrationFormFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationNotifierProvider);
    final notifier = ref.read(vendorRegistrationNotifierProvider.notifier);

    return Form(
      key: notifier.formKey,
      child: Column(
        children: <Widget>[
          CustomTextFormField(
            labelText: Work4MeText.firstName,
            hintText: Work4MeText.firstName,
            controller: notifier.firstNameController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validator.validateName,
            isValidated: state.form1IsValidated,
            textCapitalization: TextCapitalization.words,
          ),
          CustomTextFormField(
            labelText: Work4MeText.lastName,
            hintText: Work4MeText.lastName,
            controller: notifier.lastNameController,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            validator: Validator.validateName,
            isValidated: state.form1IsValidated,
          ),
          CustomTextFormField(
            labelText: Work4MeText.email,
            hintText: 'example@gmail.com',
            controller: notifier.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validator.validateEmail,
            isValidated: state.form1IsValidated,
          ),
          CustomTextFormField(
            labelText: 'Phone Number',
            keyboardType: TextInputType.phone,
            controller: notifier.phoneNumberController,
            textInputAction: TextInputAction.next,
            maxLength: 11,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          ChevronButton(
            hintText: Work4MeText.gender,
            text: state.gender?.name.title,
            validator: Validator.validateName,
            onPressed: () => notifier.onTapGender(context),
          ),
          ChevronButton(
            hintText: Work4MeText.dob,
            text: state.dob?.toStr(),
            validator: Validator.validateName,
            onPressed: () => notifier.onTapDOB(context),
          ),
          CustomTextFormField(
            labelText: Work4MeText.createPassword,
            controller: notifier.password1Controller,
            textInputAction: TextInputAction.next,
            validator: Validator.validatePassword1,
            isValidated: state.form1IsValidated,
            obscureText: state.obscureText,
            suffixIcon: IconButton(
              onPressed: notifier.toggleObscureText,
              icon: SvgPicture.asset(state.obscureText
                  ? Work4MeSvgAssets.eyeSlash
                  : Work4MeSvgAssets.eye),
            ),
          ),
          CustomTextFormField(
            labelText: Work4MeText.confirmPassword,
            controller: notifier.password2Controller,
            textInputAction: TextInputAction.done,
            validator: (value) => Validator.validatePassword2(
                value, notifier.password1Controller.text),
            isValidated: state.form1IsValidated,
            obscureText: state.obscureText,
            suffixIcon: IconButton(
              onPressed: notifier.toggleObscureText,
              icon: SvgPicture.asset(state.obscureText
                  ? Work4MeSvgAssets.eyeSlash
                  : Work4MeSvgAssets.eye),
            ),
          ),
          TermsAndConditionLayout(
            value: state.checkboxValue,
            isValidated: state.form1IsValidated,
            onHypertextTap: () {},
            onPressed: notifier.toggleCheckbox,
          ),
          SizedBox(height: 40.h),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            child: Form(
              key: notifier.formKey,
              child: Column(
                children: <Widget>[
                  CustomTextFormField(
                    labelText: Work4MeText.firstName,
                    hintText: Work4MeText.firstName,
                    controller: notifier.firstNameController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: Validator.validateName,
                    isValidated: state.form1IsValidated,
                    textCapitalization: TextCapitalization.words,
                  ),
                  CustomTextFormField(
                    labelText: Work4MeText.lastName,
                    hintText: Work4MeText.lastName,
                    controller: notifier.lastNameController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    validator: Validator.validateName,
                    isValidated: state.form1IsValidated,
                  ),
                  CustomTextFormField(
                    labelText: Work4MeText.email,
                    hintText: 'example@gmail.com',
                    controller: notifier.emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: Validator.validateEmail,
                    isValidated: state.form1IsValidated,
                  ),
                  CustomTextFormField(
                    labelText: 'Phone Number',
                    keyboardType: TextInputType.phone,
                    controller: notifier.phoneNumberController,
                    textInputAction: TextInputAction.next,
                    maxLength: 11,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  ChevronButton(
                    hintText: Work4MeText.gender,
                    text: state.gender?.name.title,
                    validator: Validator.validateName,
                    onPressed: () => notifier.onTapGender(context),
                  ),
                  ChevronButton(
                    hintText: Work4MeText.dob,
                    text: state.dob?.toStr(),
                    validator: Validator.validateName,
                    onPressed: () => notifier.onTapDOB(context),
                  ),
                  CustomTextFormField(
                    labelText: Work4MeText.createPassword,
                    controller: notifier.password1Controller,
                    textInputAction: TextInputAction.next,
                    validator: Validator.validatePassword1,
                    isValidated: state.form1IsValidated,
                    obscureText: state.obscureText,
                    suffixIcon: IconButton(
                      onPressed: notifier.toggleObscureText,
                      icon: SvgPicture.asset(state.obscureText
                          ? Work4MeSvgAssets.eyeSlash
                          : Work4MeSvgAssets.eye),
                    ),
                  ),
                  CustomTextFormField(
                    labelText: Work4MeText.confirmPassword,
                    controller: notifier.password2Controller,
                    textInputAction: TextInputAction.done,
                    validator: (value) => Validator.validatePassword2(
                        value, notifier.password1Controller.text),
                    isValidated: state.form1IsValidated,
                    obscureText: state.obscureText,
                    suffixIcon: IconButton(
                      onPressed: notifier.toggleObscureText,
                      icon: SvgPicture.asset(state.obscureText
                          ? Work4MeSvgAssets.eyeSlash
                          : Work4MeSvgAssets.eye),
                    ),
                  ),
                  TermsAndConditionLayout(
                    value: state.checkboxValue,
                    isValidated: state.form1IsValidated,
                    onHypertextTap: () {},
                    onPressed: notifier.toggleCheckbox,
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
