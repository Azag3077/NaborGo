import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../components/app_bar.dart';
import '../../../../components/buttons.dart';
import '../../../../components/layout.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/text_constants.dart';
import '../../../../services/models/user.dart';
import '../../../../utils/validators.dart';
import 'provider.dart';

class CustomerRegistrationScreen extends ConsumerWidget {
  const CustomerRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(customerRegistrationNotifierProvider);
    final notifier = ref.read(customerRegistrationNotifierProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.customerReg,
        subtitle: Work4MeText.customerRegSub,
      ),
      body: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Column(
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
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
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
              ),
            ),
            SizedBox(height: 12.0.h),
            Row(
              children: <Widget>[
                Expanded(
                  child: CustomFilledButton(
                    text: Work4MeText.register,
                    isDisabled: notifier.shouldDisable1,
                    onPressed: () => notifier.onCustomerRegister(context),
                    disabledToastMessage: 'Please fill all fields',
                  ),
                ),
                SizedBox(width: 12.0.w),
                Expanded(
                  child: CustomOutlinedButton(
                    text: 'Skip for now',
                    onPressed: () => notifier.onSkip(context, Role.customer),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
