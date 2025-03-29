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

class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final _key1 = GlobalKey();
  final _key2 = GlobalKey();

  double _childHeight = 0;

  @override
  double get minExtent => _childHeight;

  @override
  double get maxExtent => _childHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final renderBox1 = _key1.currentContext?.findRenderObject() as RenderBox?;
      final renderBox2 = _key2.currentContext?.findRenderObject() as RenderBox?;
      final h1 = renderBox1?.size.height;
      final h2 = renderBox2?.size.height;
      final height = (h1 ?? 0) + (h2 ?? 0);

      if (h1 != null && h2 != null && _childHeight != height) {
        _childHeight = height;

        if (context is Element) context.markNeedsBuild();
      }
    });

    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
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
                key: _key1,
                padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 0),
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
                          fontSize: 12.0,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GridView(
                key: _key2,
                shrinkWrap: true,
                padding: EdgeInsets.all(16.0.sp),
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 16.0.w,
                  mainAxisSpacing: 8.0.h,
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
                            notifier.onQuickRequest(context, service.id),
                      );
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
      },
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
