import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/spinner.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/app_routes.dart';
import '../../../../routers/router.dart';
import '../../../../utils/snack_bar.dart';
import '../../../vendor_profile/components/bottom_sheet.dart';
import '../../utils/kyc_success_handler.dart';

final kycStep6BvnPageProvider =
    AutoDisposeNotifierProvider<_Notifier, String>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<String> {
  final _formKey = GlobalKey<FormState>();

  GlobalKey<FormState> get formKey => _formKey;

  @override
  String build() => '';

  void onChanged(String value) => state = value;

  Future<void> onConfirm(BuildContext context) async {
    if (!formKey.currentState!.validate()) return HapticFeedback.vibrate();

    showSpinnerDialog(context);
    final response = await DocumentsService.documentsBvn(state);

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        'There was a problem uploading your document. '
        'Please try again in some minutes.',
        SnackBarType.error,
      );
    }

    return _handleSuccess(context);
  }

  Future<void> _handleSuccess(BuildContext context) async {
    final result = await showModalBottomSheet<int?>(
      context: context,
      enableDrag: false,
      isScrollControlled: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 600),
      ),
      builder: (_) => SuccessfulBottomSheet(
        imageWidget: Padding(
          padding: EdgeInsets.symmetric(vertical: 42.0.h),
          child: Image.asset(ImageAssetNames.scanningList),
        ),
        title: 'Thanks! We’ll review your documents within 1 hour',
        titleStyle: TextStyle(
          color: const Color(0XFF1F1F1F),
          fontSize: 16.spMin,
          fontWeight: FontWeight.w600,
          fontFamily: Work4MeAssetsPath.work4MeFont,
        ),
        subtitleWidget: Padding(
          padding: EdgeInsets.symmetric(horizontal: 48.0.w),
          child: Text.rich(
            textAlign: TextAlign.center,
            TextSpan(
              text: 'Get ready to start using the ',
              children: <InlineSpan>[
                TextSpan(
                  text: 'NaborGo',
                  style: TextStyle(
                    color: epicBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.0.spMin,
                  ),
                ),
                const TextSpan(text: ' app!'),
              ],
            ),
          ),
        ),
        actionButtonText: 'Got it',
        showBackButton: false,
      ),
    );

    if (!context.mounted || result != 0) return;

    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }
}
