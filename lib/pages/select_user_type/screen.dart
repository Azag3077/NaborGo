import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import 'components/card.dart';
import 'provider.dart';

class SelectUserTypeScreen extends ConsumerStatefulWidget {
  const SelectUserTypeScreen({super.key});

  static const routeName = 'select-user-type';

  @override
  ConsumerState<SelectUserTypeScreen> createState() =>
      _SelectUserTypeScreenState();
}

class _SelectUserTypeScreenState extends ConsumerState<SelectUserTypeScreen> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(selectUserTypePageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(Work4MeText.selectCustomerType),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 32.0.w,
                  vertical: 16.0.h,
                ),
                child: Center(
                  child: Column(
                    spacing: 24.0,
                    children: <Widget>[
                      UserTypeCard(
                        title: Work4MeText.customer,
                        subtitle: Work4MeText.customerSub,
                        centerImage: ImageAssetNames.customer,
                        leftImage: ImageAssetNames.customerLeft,
                        rightImage: ImageAssetNames.customerRight,
                        onPressed: () => notifier.onSelect(context, true),
                      ),
                      UserTypeCard(
                        title: Work4MeText.vendor,
                        subtitle: Work4MeText.vendorSub,
                        centerImage: ImageAssetNames.vendor,
                        leftImage: ImageAssetNames.vendorLeft,
                        rightImage: ImageAssetNames.vendorRight,
                        onPressed: () => notifier.onSelect(context, false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => notifier.onSignIn(context),
              child: Text.rich(
                TextSpan(
                  text: Work4MeText.alreadyHaveAccount,
                  style: Work4MeTextStyle.caption1Medium,
                  children: <InlineSpan>[
                    TextSpan(
                      text: Work4MeText.signIn,
                      style: TextStyle(color: epicBlue),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}
