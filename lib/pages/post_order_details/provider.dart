import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/asset_path.dart';
import '../../routers/app_routes.dart';
import '../rate_vendor/page.dart';
import '../../components/dialog.dart';

final postOrderDetailPageProvider = Provider((_) => _Provider());

class _Provider {
  Future<void> onMarkAsDone(BuildContext context) async {
    final result = await showModalBottomSheet<bool?>(
      context: context,
      builder: (_) {
        return const ConfirmActionBottomSheetContent(
          icon: ImageAssetNames.chatQuestion,
          title: 'Mark Service as done?',
          subtitle: 'Are you sure your service was '
              'completed? Make sure to check well',
        );
      },
    );

    if (!context.mounted || result != true) return;

    pushNamed(context, RateVendorPage.routeName);
  }
}
