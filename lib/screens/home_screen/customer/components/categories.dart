import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../provider.dart';
import 'home_card.dart';

class CategoriesView extends ConsumerWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quickServices =
        ref.watch(customerHomeFutureProvider).value!.quickServices;
    final notifier = ref.read(customerHomeFutureProvider.notifier);

    final list = quickServices.services;
    const max = 8;
    final len = list.length;
    final end = len == max ? max : min(max - 1, len);
    final sublist = list.sublist(0, end);

    final showMoreButton = len > max;

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.h, 0),
            child: InkWell(
              onTap: () => notifier.onMoreQuickRequest(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Categories',
                    style: Work4MeTextStyle.body2SemiBold,
                  ),
                  Text(
                    'View more',
                    style: TextStyle(
                      color: epicBlue,
                      fontSize: 12.0.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          GridView(
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(
              horizontal: 16.0.w,
              vertical: 16.0.h,
            ),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 16.0.w,
              mainAxisSpacing: 8.h,
              childAspectRatio: 0.7,
            ),
            children: <Widget>[
              ...sublist.map(
                (service) {
                  return QuickRequestCard(
                      key: ValueKey<int>(service.id),
                      id: service.id,
                      iconUrl: service.iconUrl,
                      color: service.iconBgColor,
                      text: service.name,
                      onPressed: () =>
                          notifier.onQuickRequest(context, service.id));
                },
              ),
              if (showMoreButton)
                QuickRequestCard(
                  key: const ValueKey<int>(-1),
                  iconUrl: Work4MeSvgAssets.more,
                  color: serviceColor8,
                  text: Work4MeText.service8,
                  onPressed: () => notifier.onMoreQuickRequest(context),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  const StickyHeaderDelegate({
    required this.child,
    required this.childHeight,
  });

  final Widget child;
  final double childHeight;

  @override
  double get minExtent => childHeight;

  @override
  double get maxExtent => childHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
