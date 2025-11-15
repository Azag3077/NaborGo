import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../home_screen/customer/components/home_card.dart';
import 'search_screen_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  static const routeName = 'search';

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final ScrollController _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    // Add scroll listener to fetch next page when near bottom
    _scrollController.addListener(() {
      final state = ref.read(searchServicesFutureNotifierProvider);
      final notifier = ref.read(searchServicesFutureNotifierProvider.notifier);

      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !state.isFetching &&
          state.hasMore) {
        notifier.fetchNextPage();
      }
    });

    // Initial fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(searchServicesFutureNotifierProvider.notifier);
      notifier.initialize(_focusNode);
      notifier.fetchInitial();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchServicesFutureNotifierProvider);
    final notifier = ref.read(searchServicesFutureNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.searchService)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: CustomTextFormField(
                hintText: Work4MeText.searchService,
                onChanged: notifier.onChanged,
                prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
                suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
                focusNode: _focusNode,
              ),
            ),
            SizedBox(height: 8.0.h),
            Expanded(
              child: state.isFetching && state.services.isEmpty
                  ? const QuickRequestLoadingGrid(length: 28)
                  : RefreshIndicator(
                      onRefresh: notifier.retry,
                      child: state.services.isEmpty
                          ? const Center(child: Text('No results found.'))
                          : Builder(
                              builder: (context) {
                                final screenWidth = MediaQuery.of(context).size.width;
                                final crossAxisCount = screenWidth < 360 ? 3 : 4;
                                final spacing = screenWidth < 360 ? 24.0.w : 32.0.w;
                                
                                return GridView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.all(16.0).dg,
                                  itemCount: state.services.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: spacing,
                                    mainAxisSpacing: 8.h,
                                    childAspectRatio: 0.75,
                                  ),
                                  itemBuilder: (context, index) {
                                    final service = state.services[index];
                                    return QuickRequestCard(
                                      key: ValueKey<int>(service.id),
                                      id: service.id,
                                      iconUrl: service.iconUrl,
                                      color: service.iconBgColor,
                                      text: service.agentNoun,
                                      onPressed: () =>
                                          notifier.onQuickRequest(context, service),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
