import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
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

    // Sync TabController with state provider
    if (_tabController.index != currentTabIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tabController.index != currentTabIndex) {
          _tabController.animateTo(currentTabIndex);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16.w,
        title: const Text('Neighbors'),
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
          // Modern segmented control style tabs
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 8.h),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.all(4.w),
              child: Row(
                children: [
                  _TabButton(
                    label: 'Feed',
                    icon: Icons.group_rounded,
                    isSelected: currentTabIndex == 0,
                    onTap: () {
                      ref.read(helpFeedPageTabIndexStateProvider.notifier).state = 0;
                    },
                  ),
                  if (userRole.isCurrentUserCustomer) ...[
                    SizedBox(width: 4.w),
                    _TabButton(
                      label: 'My Posts',
                      icon: Icons.edit_note_rounded,
                      isSelected: currentTabIndex == 1,
                      onTap: () {
                        ref.read(helpFeedPageTabIndexStateProvider.notifier).state = 1;
                      },
                    ),
                  ],
                  SizedBox(width: 4.w),
                  _TabButton(
                    label: 'Offers',
                    icon: Icons.message_rounded,
                    isSelected: currentTabIndex == (userRole.isCurrentUserCustomer ? 2 : 1),
                    onTap: () {
                      final targetIndex = userRole.isCurrentUserCustomer ? 2 : 1;
                      ref.read(helpFeedPageTabIndexStateProvider.notifier).state = targetIndex;
                    },
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(), // Disable swipe gesture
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

    final Color pillBg = isDark ? const Color(0xFF2B2F33) : Colors.grey.shade50;
    final Color pillBorder =
        isDark ? const Color(0xFF3A4046) : Colors.grey.shade200;
    final Color textColor =
        isDark ? const Color(0xFFE6E8EA) : Colors.grey.shade800;
    final Color iconColor =
        isDark ? const Color(0xFFAAB0B6) : Colors.grey.shade700;

    return Container(
      margin: EdgeInsets.only(right: 4.w),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(10.0.r),
        border: Border.all(color: pillBorder, width: 1),
      ),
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
                  subColor: iconColor,
                ))
            .toList(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.0.w, vertical: 8.0.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                _getFilterIcon(filterKey),
                size: 18.sp,
                color: iconColor,
              ),
              4.0.horizontalSpace,
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18.sp,
                color: iconColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getFilterSubtitle(FilterKey key) {
    switch (key) {
      case FilterKey.$Default:
        return 'Show all neighbor posts';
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

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18.sp,
                  color: isSelected ? epicBlue : const Color(0xFF6B7280),
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? epicBlue : const Color(0xFF6B7280),
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
