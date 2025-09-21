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

    final String title =
        signingInAsGuest ? 'Continue as a guest' : 'Who are you signing up as?';

    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16.0.spMin,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF111827),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 16.0.h),
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      UserTypeCard(
                        title: Work4MeText.customer,
                        subtitle:
                            'Get quick help from neighbors and verified vendors.',
                        centerImage: ImageAssetNames.customer,
                        leftImage: ImageAssetNames.customerLeft,
                        rightImage: ImageAssetNames.customerRight,
                        onPressed: () =>
                            notifier.onSelect(context, true, signingInAsGuest),
                      ),
                      20.0.verticalSpace,
                      UserTypeCard(
                        title: Work4MeText.vendor,
                        subtitle:
                            'Become a verified vendor and start earning today.',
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

              // Footer link
              Padding(
                padding: EdgeInsets.only(bottom: 16.0.h, top: 8.0.h),
                child: TextButton(
                  onPressed: () => notifier.onSignIn(context),
                  child: Text.rich(
                    TextSpan(
                      text: Work4MeText.alreadyHaveAccount,
                      style: Work4MeTextStyle.caption1Regular.copyWith(
                        color: const Color(0xFF6B7280),
                      ),
                      children: <InlineSpan>[
                        ClickableTextSpan(
                          text: Work4MeText.signIn,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
