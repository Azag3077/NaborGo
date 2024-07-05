import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../utils/app_bar.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';
import '../../utils/validators.dart';
import 'controller.dart';
import 'providers.dart';

class LoginScreen extends ConsumerStatefulWidget with LoginController {
  LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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
    final passwordObscureText = ref.watch(passwordObscureTextProvider);
    final disableActionButton = ref.watch(disableActionButtonProvider);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.loginTitle,
        subtitle: Work4MeText.loginSubitle,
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
                      CustomTextField(
                        labelText: Work4MeText.emailOrPhoneNumber,
                        controller: widget.nameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateEmailOrPhoneNumber,
                        isValidated: isValidated,
                        margin: EdgeInsets.only(bottom: 16.h),
                      ),
                      CustomTextField(
                        labelText: Work4MeText.password,
                        controller: widget.passwordController,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateLoginPassword,
                        isValidated: isValidated,
                        obscureText: passwordObscureText,
                        suffixIcon: IconButton(
                          onPressed: () => ref
                              .read(passwordObscureTextProvider.notifier)
                              .update((state) => !state),
                          icon: SvgPicture.asset(passwordObscureText
                              ? Work4MeSvgAssets.eyeSlash
                              : Work4MeSvgAssets.eye),
                        ),
                        margin: EdgeInsets.only(bottom: 16.h),
                      ),
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.0.h),
            CustomFilledButton(
              text: Work4MeText.login,
              isDisabled: disableActionButton,
              onPressed: () => widget.onLogin(ref),
            ),
            SizedBox(height: 16.0.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(Work4MeText.noAccountYet),
                CustomTextButton(
                  text: Work4MeText.signIn,
                  onPressed: () => widget.onSignIn(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
