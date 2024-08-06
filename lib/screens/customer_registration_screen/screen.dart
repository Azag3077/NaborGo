import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/app_bar.dart';
import '../../components/buttons.dart';
import '../../components/layout.dart';
import '../../components/text_fields.dart';
import '../../components/validators.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import 'controller.dart';
import 'providers.dart';

class CustomerRegistrationScreen extends ConsumerStatefulWidget
    with CustomerRegistrationController {
  CustomerRegistrationScreen({super.key});

  @override
  ConsumerState<CustomerRegistrationScreen> createState() =>
      _CustomerRegistrationScreenState();
}

class _CustomerRegistrationScreenState
    extends ConsumerState<CustomerRegistrationScreen> {
  @override
  void initState() {
    widget.initializeTextEditingListener(ref);
    super.initState();
  }

  @override
  void dispose() {
    widget.disposeTextEditingControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isValidated = ref.watch(isValidatedProvider);
    final checkboxValue = ref.watch(checkboxValueProvider);
    final password1ObscureText = ref.watch(password1ObscureTextProvider);
    final password2ObscureText = ref.watch(password2ObscureTextProvider);
    final disableActionButton = ref.watch(disableActionButtonProvider);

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
              child: SingleChildScrollView(
                child: Form(
                  key: widget.formKey,
                  child: Column(
                    children: <Widget>[
                      CustomTextFormField(
                        labelText: Work4MeText.firstName,
                        hintText: Work4MeText.firstName,
                        controller: widget.firstNameController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateName,
                        isValidated: isValidated,
                        textCapitalization: TextCapitalization.words,
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.lastName,
                        hintText: Work4MeText.lastName,
                        controller: widget.lastNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        validator: Validator.validateName,
                        isValidated: isValidated,
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.email,
                        hintText: 'example@gmail.com',
                        controller: widget.emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateEmail,
                        isValidated: isValidated,
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.createPassword,
                        controller: widget.password1Controller,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validatePassword1,
                        isValidated: isValidated,
                        obscureText: password1ObscureText,
                        suffixIcon: IconButton(
                          onPressed: () => ref
                              .read(password1ObscureTextProvider.notifier)
                              .update((state) => !state),
                          icon: SvgPicture.asset(password1ObscureText
                              ? Work4MeSvgAssets.eyeSlash
                              : Work4MeSvgAssets.eye),
                        ),
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.confirmPassword,
                        controller: widget.password2Controller,
                        textInputAction: TextInputAction.done,
                        validator: (value) => Validator.validatePassword2(
                            value, widget.password1Controller.text),
                        isValidated: isValidated,
                        obscureText: password2ObscureText,
                        suffixIcon: IconButton(
                          onPressed: () => ref
                              .read(password2ObscureTextProvider.notifier)
                              .state = !password2ObscureText,
                          icon: SvgPicture.asset(password2ObscureText
                              ? Work4MeSvgAssets.eyeSlash
                              : Work4MeSvgAssets.eye),
                        ),
                      ),
                      TermsAndConditionLayout(
                        value: checkboxValue,
                        isValidated: isValidated,
                        onHypertextTap: () {},
                        onPressed: () => ref
                            .read(checkboxValueProvider.notifier)
                            .state = !checkboxValue,
                      ),
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.0.h),
            CustomFilledButton(
              text: Work4MeText.register,
              isDisabled: !checkboxValue || disableActionButton,
              onPressed: () => widget.onRegister(ref),
            ),
          ],
        ),
      ),
    );
  }
}
