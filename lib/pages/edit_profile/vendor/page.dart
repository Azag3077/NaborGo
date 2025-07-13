import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/app_bar.dart';
import '../../../components/list_tile.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_constants.dart';
import '../provider.dart';

class VendorEditProfileScreen extends ConsumerWidget {
  const VendorEditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ModalRoute.of(context)!.settings.arguments as String;
    ref.watch(editProfileNotifierProvider);
    final notifier = ref.read(editProfileNotifierProvider.notifier);

    return Scaffold(
      appBar: CustomAppBar(
        title: title,
        subtitle: Work4MeText.editProfileSub,
      ),
      body: Column(
        children: <Widget>[
          CustomListTile(
            onTap: () => notifier.onMyService(context),
            leadingSvgIconPath: Work4MeSvgAssets.suitcase,
            titleText: Work4MeText.myService,
          ),
          CustomListTile(
            onTap: () => notifier.onBankAccountDetails(context),
            leadingSvgIconPath: Work4MeSvgAssets.bank,
            titleText: Work4MeText.bankAccountDetails,
          ),
          // CustomListTile(
          //   onTap: () => notifier.onValidDocUpload(context),
          //   leadingSvgIconPath: Work4MeSvgAssets.document,
          //   titleText: Work4MeText.validDocUpload,
          // ),
        ],
      ),
    );
  }
}
