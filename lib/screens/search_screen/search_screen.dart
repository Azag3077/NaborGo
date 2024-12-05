import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/error_widget.dart';
import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../home_screen/components/home_card.dart';
import 'search_screen_provider.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skipLoading = ref.watch(skipLoadingStateProvider);
    final stateAsyncValue = ref.watch(searchServicesFutureNotifierProvider);
    final notifier = ref.read(searchServicesFutureNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.searchService)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: CustomTextField(
              hintText: Work4MeText.searchService,
              onChanged: notifier.onChanged,
              prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
              suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
              autofocus: true,
            ),
          ),
          SizedBox(height: 8.0.h),
          Expanded(
            child: stateAsyncValue.when(
              skipLoadingOnRefresh: skipLoading,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (Object error, StackTrace stackTrace) {
                // ref.read(skipLoadingStateProvider.notifier).state = false;
                return FutureErrorWidget(
                  error: error,
                  stackTrace: stackTrace,
                  actionCallback: () =>
                      ref.invalidate(searchServicesFutureNotifierProvider),
                );
              },
              data: (data) {
                return RefreshIndicator(
                  onRefresh: notifier.onRefresh,
                  child: GridView(
                    padding: const EdgeInsets.all(16.0).dg,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 16.0.w,
                      mainAxisSpacing: 8.h,
                      childAspectRatio: 0.7,
                    ),
                    children: <Widget>[
                      ...data.map(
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
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
