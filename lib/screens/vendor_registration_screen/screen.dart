import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_constants.dart';
import '../../utils/app_bar.dart';
import '../../utils/buttons.dart';
import 'components/document_page.dart';
import 'components/form_fields_page.dart';
import 'providers.dart';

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
        appBar: const CustomAppBar(
          title: Work4MeText.vendorReg,
          subtitle: Work4MeText.vendorRegSub,
        ),
        body: Column(
          children: <Widget>[
            Expanded(
              child: PageView(
                controller: notifier.pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: notifier.updatePageIndex,
                children: <Widget>[
                  const FormFieldsPage(),
                  DocumentPage(),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0.w),
              child: CustomFilledButton(
                text: Work4MeText.continueStr,
                // isDisabled: !checkboxValue || disableActionButton,
                isDisabled: notifier.shouldDisable,
                onPressed: () => notifier.onContinue(context),
              ),
            ),
            SizedBox(height: 20.0.h),
          ],
        ),
      ),
    );
  }
}
