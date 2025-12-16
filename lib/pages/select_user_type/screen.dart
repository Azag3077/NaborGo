import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../login/provider.dart';
import 'components/card.dart';
import 'provider.dart';

class SelectUserTypeScreen extends ConsumerStatefulWidget {
  const SelectUserTypeScreen(this.signingInAsGuest, {super.key});

  final bool signingInAsGuest;

  static const routeName = 'select-user-type';

  @override
  ConsumerState<SelectUserTypeScreen> createState() =>
      _SelectUserTypeScreenState();
}

class _SelectUserTypeScreenState extends ConsumerState<SelectUserTypeScreen> {
  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(selectUserTypePageProvider.notifier);

    final String title = widget.signingInAsGuest
        ? 'Continue as a guest'
        : 'Who are you signing up as?';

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
                        onPressed: () => notifier.onSelect(
                            context, true, widget.signingInAsGuest),
                      ),
                      20.0.verticalSpace,
                      UserTypeCard(
                        title: Work4MeText.vendor,
                        subtitle:
                            'Become a verified vendor and start earning today.',
                        centerImage: ImageAssetNames.vendor,
                        leftImage: ImageAssetNames.vendorLeft,
                        rightImage: ImageAssetNames.vendorRight,
                        onPressed: () => notifier.onSelect(
                            context, false, widget.signingInAsGuest),
                      ),
                    ],
                  ),
                ),
              ),

              // Footer link
              Padding(
                padding: EdgeInsets.only(bottom: 20.0.h, top: 12.0.h),
                child: TextButton(
                  onPressed: () => notifier.onSignIn(context),
                  style: TextButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  ),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: const Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: 'Log in',
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: const Color(0xFF066DD1),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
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
