import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_style_constants.dart';
import 'community/page.dart';
import 'my_post/page.dart';
import 'my_responses/page.dart';
import 'community/provider.dart';

class HelpFeedPage extends ConsumerStatefulWidget {
  const HelpFeedPage({super.key});

  static const routeName = 'help-feed';

  @override
  ConsumerState<HelpFeedPage> createState() => _HelpFeedPageState();
}

class _HelpFeedPageState extends ConsumerState<HelpFeedPage> {
  final ScrollController _scrollController = ScrollController();

  late final LayerLink _layerLink = LayerLink();
  OverlayEntry? _filterOverlay;

  @override
  void dispose() {
    _scrollController.dispose();
    _filterOverlay?.remove();
    super.dispose();
  }

  void _showCustomFilterMenu(BuildContext context) {
  final RenderBox overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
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
              width: 180.w,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(-110.w, 36.h),
                child: Material(
                  color: Colors.transparent,
                  child: FadeTransition(
                    opacity: const AlwaysStoppedAnimation(1),
                    child: ScaleTransition(
                      scale: const AlwaysStoppedAnimation(1),
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                                child: Text(
                                  'Filter by',
                                  style: Work4MeTextStyle.body2SemiBold.copyWith(
                                    fontSize: 14.sp,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              ...FilterKey.values.map((filterKey) {
                                final isSelected = filterKeys.contains(filterKey);
                                return InkWell(
                                  borderRadius: BorderRadius.circular(8.r),
                                  onTap: () {
                                    notifier.onFilterTabSwitch(filterKey, _scrollController);
                                    _removeFilterOverlay();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                      horizontal: 12.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.blue.shade50 : null,
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            filterKey.label,
                                            style: Work4MeTextStyle.body2Regular.copyWith(
                                              color: isSelected ? Colors.blue : Colors.black87,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                            decoration: BoxDecoration(
                                              color: Colors.blue,
                                              borderRadius: BorderRadius.circular(16.r),
                                            ),
                                            child: Text(
                                              'Selected',
                                              style: TextStyle(
                                                fontSize: 10.sp,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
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
              CompositedTransformTarget(
                link: _layerLink,
                child: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showCustomFilterMenu(context),
                ),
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
