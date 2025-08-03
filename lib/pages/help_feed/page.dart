import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_style_constants.dart';
import '../../utils/providers.dart';
import 'community/page.dart';
import 'community/provider.dart';
import 'my_post/page.dart';
import 'my_responses/page.dart';
import 'providers.dart';

class HelpFeedPage extends ConsumerStatefulWidget {
  const HelpFeedPage({super.key});

  static const routeName = 'help-feed';

  @override
  ConsumerState<HelpFeedPage> createState() => _HelpFeedPageState();
}

class _HelpFeedPageState extends ConsumerState<HelpFeedPage>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;

  late final _layerLink = LayerLink();
  OverlayEntry? _filterOverlay;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_tabControllerListener);
  }

  @override
  void dispose() {
    _tabController.removeListener(_tabControllerListener);
    _scrollController.dispose();
    _tabController.dispose();
    _filterOverlay?.remove();
    super.dispose();
  }

  void _tabControllerListener() {
    if (!_tabController.indexIsChanging) {
      final index = _tabController.index;
      ref.read(helpFeedPageTabIndexStateProvider.notifier).state = index;
    }
  }

  void _showCustomFilterMenu() {
    final filterKeys = ref.read(filterKeysStateProvider);
    final notifier = ref.read(communityTabProvider.notifier);

    _filterOverlay?.remove();
    _filterOverlay = OverlayEntry(
      builder: (context) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _removeFilterOverlay,
          onPanStart: (_) => _removeFilterOverlay(),
          child: Stack(
            children: [
              Positioned(
                width: 150.w,
                child: CompositedTransformFollower(
                  link: _layerLink,
                  showWhenUnlinked: false,
                  offset: Offset(-80.w, 36.h),
                  child: Material(
                    elevation: 6,
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      shrinkWrap: true,
                      itemCount: FilterKey.values.length,
                      separatorBuilder: (_, __) => Divider(
                          height: 1,
                          thickness: 0.4,
                          color: Colors.grey.shade300),
                      itemBuilder: (context, index) {
                        final filterKey = FilterKey.values[index];
                        final isSelected = filterKeys.contains(filterKey);

                        return InkWell(
                          onTap: () {
                            notifier.onFilterTabSwitch(
                                filterKey, _scrollController);
                            _removeFilterOverlay();
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 8.h, horizontal: 12.w),
                            child: Row(
                              children: [
                                if (isSelected)
                                  Icon(Icons.check,
                                      size: 16.w, color: Colors.blue)
                                else
                                  const SizedBox(width: 16),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    filterKey.label,
                                    style: Work4MeTextStyle.body2Regular
                                        .copyWith(fontSize: 13.sp),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    Overlay.of(context).insert(_filterOverlay!);
  }

  void _removeFilterOverlay() {
    _filterOverlay?.remove();
    _filterOverlay = null;
  }

  @override
  Widget build(BuildContext context) {
    final currentTabIndex = ref.watch(helpFeedPageTabIndexStateProvider);
    final userRole = ref.read(userProfileProvider)!.roleNames.first;

    return DefaultTabController(
      length: userRole.isVendor ? 2 : 3,
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          titleSpacing: 16.w,
          title: const Text('Community'),
          actions: <Widget>[
            if (currentTabIndex == 0)
              CompositedTransformTarget(
                link: _layerLink,
                child: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: _showCustomFilterMenu,
                ),
              ),
          ],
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
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  color: Colors.blue.shade50,
                ),
                indicatorPadding: EdgeInsets.symmetric(
                  horizontal: 6.w,
                  vertical: 6.h,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.black54,
                labelStyle: Work4MeTextStyle.body2SemiBold.copyWith(
                  color: Colors.blue,
                ),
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
                          const Text('Feed'),
                        ],
                      ),
                    ),
                  ),

                  if (userRole.isCurrentUserCustomer)
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.edit_note, size: 20),
                          SizedBox(width: 6.w),
                          const Text('My Posts'),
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
                          const Text('Offers Made'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: <Widget>[
                  CommunityTab(
                    key: const PageStorageKey('CommunityTabPageKey'),
                    scrollController: _scrollController,
                  ),
                  if (userRole.isCurrentUserCustomer)
                    const MyPostTab(key: PageStorageKey('MyPostTabPageKey')),
                  const MyResponseTab(
                      key: PageStorageKey('MyResponseTabPageKey')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
