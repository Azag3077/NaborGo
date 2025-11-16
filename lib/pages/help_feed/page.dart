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
  const HelpFeedPage(this.length, {super.key});
  final int length;

  @override
  ConsumerState<HelpFeedPage> createState() => _HelpFeedPageState();
}

class _HelpFeedPageState extends ConsumerState<HelpFeedPage>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;

  OverlayEntry? _filterOverlay;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.length, vsync: this);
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

  @override
  Widget build(BuildContext context) {
    final currentTabIndex = ref.watch(helpFeedPageTabIndexStateProvider);
    final userRole = ref.read(userProfileProvider)!.roleNames.first;

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16.w,
        title: const Text('Community'),
        actions: <Widget>[
          if (currentTabIndex == 0) ...[
            _FilterButton(
              scrollController: _scrollController,
            ),
            8.0.horizontalSpace,
          ],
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
    );
  }
}

class _FilterButton extends ConsumerWidget {
  const _FilterButton({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterKeys = ref.watch(filterKeysStateProvider);
    final notifier = ref.read(communityTabProvider.notifier);

    final filterKey = filterKeys.isEmpty ? FilterKey.$Default : filterKeys.first;
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color pillBg = isDark ? const Color(0xFF2B2F33) : Colors.white;
    final Color pillBorder =
        isDark ? const Color(0xFF3A4046) : const Color(0xFFD7DCE2);
    final Color textColor =
        isDark ? const Color(0xFFE6E8EA) : const Color(0xFF2C3136);
    final Color subColor =
        isDark ? const Color(0xFFAAB0B6) : const Color(0xFF61666B);

    return Material(
      color: pillBg,
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: .04),
      shape: StadiumBorder(side: BorderSide(color: pillBorder, width: 1)),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<FilterKey>(
        tooltip: 'Filter posts',
        initialValue: filterKey,
        onSelected: (FilterKey value) => notifier.onFilterTabSwitch(value, scrollController),
        offset: const Offset(0, 8),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        constraints: const BoxConstraints(minWidth: 200),
        itemBuilder: (BuildContext ctx) => FilterKey.values
            .map((key) => _menuItem(
                  value: key,
                  title: key.label,
                  subtitle: _getFilterSubtitle(key),
                  icon: _getFilterIcon(key),
                  isSelected: filterKeys.contains(key),
                  textColor: textColor,
                  subColor: subColor,
                ))
            .toList(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 7.0.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.filter_list, size: 16.0, color: subColor),
              SizedBox(width: 6.0.w),
              Text(
                filterKey.label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: 0.2,
                  fontSize: 13.0.spMin,
                ),
              ),
              SizedBox(width: 2.0.w),
              Icon(Icons.arrow_drop_down_rounded, color: subColor),
            ],
          ),
        ),
      ),
    );
  }

  String _getFilterSubtitle(FilterKey key) {
    switch (key) {
      case FilterKey.$Default:
        return 'Show all community posts';
      case FilterKey.$Nearest:
        return 'Posts sorted by proximity';
      case FilterKey.$Newest:
        return 'Latest posts at the top';
    }
  }

  IconData _getFilterIcon(FilterKey key) {
    switch (key) {
      case FilterKey.$Default:
        return Icons.view_list;
      case FilterKey.$Nearest:
        return Icons.location_on;
      case FilterKey.$Newest:
        return Icons.history_rounded;
    }
  }

  PopupMenuItem<FilterKey> _menuItem({
    required FilterKey value,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required Color textColor,
    required Color subColor,
  }) {
    return PopupMenuItem<FilterKey>(
      value: value,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18.0, color: subColor),
          const SizedBox(width: 10.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_rounded, size: 16.0, color: subColor),
                  ],
                ),
                const SizedBox(height: 2.0),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: subColor,
                    fontSize: 12.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
