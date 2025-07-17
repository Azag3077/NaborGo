import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_style_constants.dart';
import 'community/page.dart';
import 'my_post/page.dart';
import 'my_responses/page.dart';
import 'community/provider.dart'; // required for FilterKey and providers

class HelpFeedPage extends ConsumerStatefulWidget {
  const HelpFeedPage({super.key});

  static const routeName = 'help-feed';

  @override
  ConsumerState<HelpFeedPage> createState() => _HelpFeedPageState();
}

class _HelpFeedPageState extends ConsumerState<HelpFeedPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filterKeys = ref.watch(filterKeysStateProvider);
    final notifier = ref.read(communityTabProvider.notifier);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          titleSpacing: 16.w,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Help feed'),
              PopupMenuButton<FilterKey>(
                tooltip: 'Sort by',
                initialValue: filterKeys.first,
                onSelected: (FilterKey selected) {
                  notifier.onFilterTabSwitch(selected, _scrollController);
                },
                itemBuilder: (context) => FilterKey.values.map((filterKey) {
                  return PopupMenuItem<FilterKey>(
                    value: filterKey,
                    child: Row(
                      children: [
                        if (filterKeys.contains(filterKey))
                          Icon(Icons.check, color: Colors.blue, size: 16.w)
                        else
                          const SizedBox(width: 16),
                        SizedBox(width: 8.w),
                        Text(filterKey.label),
                      ],
                    ),
                  );
                }).toList(),
                icon: const Icon(Icons.filter_list),
              ),
            ],
          ),
        ),
        body: Column(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.grey.shade200,
                    spreadRadius: 2.32,
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  color: Colors.blue.shade50,
                ),
                indicatorPadding:
                    EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.black54,
                labelStyle:
                    Work4MeTextStyle.body2SemiBold.copyWith(color: Colors.blue),
                unselectedLabelStyle: Work4MeTextStyle.body2SemiBold,
                tabs: <Tab>[
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.group, size: 18),
                          SizedBox(width: 6.w),
                          const Text('Community'),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.edit_note, size: 20),
                          SizedBox(width: 6.w),
                          const Text('My Post'),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.message_outlined, size: 18),
                          SizedBox(width: 6.w),
                          const Text('Response'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  CommunityTab(
                    key: const PageStorageKey('CommunityTabPageKey'),
                    scrollController: _scrollController,
                  ),
                  const MyPostTab(key: PageStorageKey('MyPostTabPageKey')),
                  const MyResponseTab(key: PageStorageKey('MyResponseTabPageKey')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
