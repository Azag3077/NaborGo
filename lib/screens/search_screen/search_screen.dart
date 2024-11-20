import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import '../home_screen/components/home_card.dart';
import 'search_screen_provider.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchScreenNotifierProvider);
    final notifier = ref.read(searchScreenNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.searchService)),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: <Widget>[
            CustomTextField(
              hintText: Work4MeText.searchService,
              prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
              suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
              autofocus: true,
            ),
            SizedBox(height: 24.0.h),
            Expanded(
              child: SingleChildScrollView(
                child: GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 16.0.w,
                    mainAxisSpacing: 8.h,
                    childAspectRatio: 0.7,
                  ),
                  children: <Widget>[
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.laundry,
                      color: serviceColor1,
                      text: Work4MeText.service1,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.cleaning,
                      color: serviceColor2,
                      text: Work4MeText.service2,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.movers,
                      color: serviceColor3,
                      text: Work4MeText.service3,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.plumber,
                      color: serviceColor4,
                      text: Work4MeText.service4,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.pestControl,
                      color: serviceColor5,
                      text: Work4MeText.service5,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.painting,
                      color: serviceColor6,
                      text: Work4MeText.service6,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.repair,
                      color: serviceColor7,
                      text: Work4MeText.service7,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.laundry,
                      color: serviceColor8,
                      text: Work4MeText.service1,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.laundry,
                      color: serviceColor1,
                      text: Work4MeText.service1,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.cleaning,
                      color: serviceColor2,
                      text: Work4MeText.service2,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.movers,
                      color: serviceColor3,
                      text: Work4MeText.service3,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.plumber,
                      color: serviceColor4,
                      text: Work4MeText.service4,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.pestControl,
                      color: serviceColor5,
                      text: Work4MeText.service5,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.painting,
                      color: serviceColor6,
                      text: Work4MeText.service6,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.repair,
                      color: serviceColor7,
                      text: Work4MeText.service7,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.laundry,
                      color: serviceColor8,
                      text: Work4MeText.service1,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.laundry,
                      color: serviceColor1,
                      text: Work4MeText.service1,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.cleaning,
                      color: serviceColor2,
                      text: Work4MeText.service2,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.movers,
                      color: serviceColor3,
                      text: Work4MeText.service3,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.plumber,
                      color: serviceColor4,
                      text: Work4MeText.service4,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.pestControl,
                      color: serviceColor5,
                      text: Work4MeText.service5,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.painting,
                      color: serviceColor6,
                      text: Work4MeText.service6,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.repair,
                      color: serviceColor7,
                      text: Work4MeText.service7,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                    QuickRequestCard(
                      iconUrl: Work4MeSvgAssets.laundry,
                      color: serviceColor8,
                      text: Work4MeText.service1,
                      onPressed: () => notifier.onQuickRequest(context, 10),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
