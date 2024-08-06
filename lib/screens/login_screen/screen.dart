import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/app_bar.dart';
import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import '../../components/validators.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import 'providers.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loginNotifierProvider);
    final notifier = ref.watch(loginNotifierProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.loginTitle,
        subtitle: Work4MeText.loginSubtitle,
      ),
      body: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: notifier.formKey,
                  child: Column(
                    children: <Widget>[
                      CustomTextFormField(
                        labelText: Work4MeText.emailOrPhoneNumber,
                        controller: notifier.nameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        validator: (_) => Validator.validateEmailOrPhoneNumber(
                            notifier.nameController.text),
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.password,
                        controller: notifier.passwordController,
                        validator: (_) => Validator.validateLoginPassword(
                            notifier.passwordController.text),
                        obscureText: state.passwordObscureText,
                        suffixIcon: IconButton(
                          onPressed: notifier.toggleObscureText,
                          icon: SvgPicture.asset(state.passwordObscureText
                              ? Work4MeSvgAssets.eyeSlash
                              : Work4MeSvgAssets.eye),
                        ),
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
              isDisabled: state.disableActionButton,
              disabledToastMessage: 'Please fill all required filled',
              onPressed: () => notifier.onLogin(context),
              onTap: () => notifier.onTap(context),
            ),
            SizedBox(height: 16.0.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(Work4MeText.noAccountYet),
                CustomTextButton(
                  text: Work4MeText.signUp,
                  onPressed: () => notifier.onSignIn(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
