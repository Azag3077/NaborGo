import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import 'components/card.dart';
import 'provider.dart';

class SelectUserTypeScreen extends ConsumerWidget {
  const SelectUserTypeScreen(this.signingInAsGuest, {super.key});

  final bool signingInAsGuest;

  static const routeName = 'select-user-type';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(selectUserTypePageProvider.notifier);

    final text = signingInAsGuest ? 'Guest Mode' : 'User Type';
    return Scaffold(
      appBar: AppBar(title: Text('Select $text')),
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
                    spacing: 24.0.h,
                    children: <Widget>[
                      UserTypeCard(
                        title: Work4MeText.customer,
                        subtitle: Work4MeText.customerSub,
                        centerImage: ImageAssetNames.customer,
                        leftImage: ImageAssetNames.customerLeft,
                        rightImage: ImageAssetNames.customerRight,
                        onPressed: () =>
                            notifier.onSelect(context, true, signingInAsGuest),
                      ),
                      UserTypeCard(
                        title: Work4MeText.vendor,
                        subtitle: Work4MeText.vendorSub,
                        centerImage: ImageAssetNames.vendor,
                        leftImage: ImageAssetNames.vendorLeft,
                        rightImage: ImageAssetNames.vendorRight,
                        onPressed: () =>
                            notifier.onSelect(context, false, signingInAsGuest),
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
                    ClickableTextSpan(text: Work4MeText.signIn),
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
