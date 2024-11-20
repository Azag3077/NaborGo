import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_bar.dart';
import '../../../../components/buttons.dart';
import '../../../../constants/text_constants.dart';
import '../../../../services/models/user.dart';
import 'components/document_page.dart';
import 'components/form_fields_page.dart';
import 'components/registration_form_fields.dart';
import 'provider.dart';

class VendorRegistrationScreen extends ConsumerWidget {
  const VendorRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationNotifierProvider);
    final notifier = ref.read(vendorRegistrationNotifierProvider.notifier);

    return PopScope(
      canPop: state.pageIndex == 0,
      onPopInvoked: (_) => notifier.gotoPreviousPage(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: Work4MeText.vendorReg,
          subtitle: Work4MeText.vendorRegSub,
          onArrowBack: () => notifier.onArrowBack(context),
          actions: <Widget>[
            Padding(
              padding: EdgeInsets.only(right: 12.0.h),
              child: Text('${state.pageIndex + 1}/3'),
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(20.sp),
          child: Column(
            children: <Widget>[
              Expanded(
                child: PageView(
                  controller: notifier.pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: notifier.updatePageIndex,
                  children: const <Widget>[
                    RegistrationFormFields(),
                    FormFieldsPage(),
                    DocumentPage(),
                  ],
                ),
              ),
              SizedBox(height: 12.0.h),
              Row(
                children: <Widget>[
                  Expanded(
                    child: CustomFilledButton(
                      text: Work4MeText.continueStr,
                      isDisabled: notifier.shouldDisable2,
                      onPressed: () => notifier.onContinue(context),
                    ),
                  ),
                  SizedBox(width: 12.0.w),
                  Expanded(
                    child: CustomOutlinedButton(
                      text: 'Skip for now',
                      onPressed: () => notifier.onSkip(context, Role.vendor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
