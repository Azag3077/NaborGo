import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../components/progress_bar.dart';
import '../provider.dart';

class EmailView extends ConsumerStatefulWidget {
  const EmailView(this.email, {super.key});

  final String? email;

  @override
  ConsumerState<EmailView> createState() => _EmailViewState();
}

class _EmailViewState extends ConsumerState<EmailView> {
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(customerRegPageProvider.notifier);
      notifier.onEmailChanged(_emailController.text);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerRegPageProvider);
    final (p1, p2) = (state.password1, state.password2);
    final notifier = ref.read(customerRegPageProvider.notifier);

    return AutofillGroup(
      child: Column(
        children: <Widget>[
          CustomTextFormField(
            label: 'Email',
            hintText: 'Enter email',
            labelIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            controller: _emailController,
            onChanged: notifier.onEmailChanged,
            textInputAction: TextInputAction.next,
          ),
          CustomTextFormField(
            label: 'Password',
            labelIcon: Icons.lock,
            hintText: 'Enter password',
            keyboardType: TextInputType.visiblePassword,
            onChanged: notifier.onPassword1Changed,
            obscureText: state.obscurePassword,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              onPressed: notifier.togglePasswordVisibility,
              icon: SvgPicture.asset(
                state.obscurePassword
                    ? Work4MeSvgAssets.eyeSlash
                    : Work4MeSvgAssets.eye,
              ),
            ),
          ),
          CustomTextFormField(
            label: 'Confirm Password',
            labelIcon: Icons.lock,
            hintText: 'Re-enter password',
            keyboardType: TextInputType.visiblePassword,
            onChanged: notifier.onPassword2Changed,
            obscureText: state.obscurePassword,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              onPressed: notifier.togglePasswordVisibility,
              icon: SvgPicture.asset(
                state.obscurePassword
                    ? Work4MeSvgAssets.eyeSlash
                    : Work4MeSvgAssets.eye,
              ),
            ),
          ),
          PasswordStrengthProgressBar(
            p1,
            p1.isNotEmpty && p2.isNotEmpty && p1 == p2,
          ),
          24.0.verticalSpace,
        ],
      ),
    );
  }
}
