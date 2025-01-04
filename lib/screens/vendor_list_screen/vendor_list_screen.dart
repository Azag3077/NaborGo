import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/error_widget.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/paginated_provider.dart';
import '../home_screen/customer/components/home_card.dart';
import 'components/cards.dart';
import 'vendor_list_provider.dart';

class VendorListScreen extends ConsumerWidget {
  const VendorListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ModalRoute.of(context)!.settings.arguments as int;
    final stateAsyncValue = ref.watch(vendorListFutureNotifierProvider(id));
    final notifier = ref.read(vendorListFutureNotifierProvider(id).notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.selectAVendor)),
      body: stateAsyncValue.when(
        loading: () => const ServiceLoadingListView(lenght: 6),
        error: (Object error, StackTrace stackTrace) {
          return FutureErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => notifier.onRefresh(true),
          );
        },
        data: (data) {
          if (data.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16.0.sp),
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 64.0),
                    Icon(
                      Icons.blinds_closed,
                      color: Colors.grey.shade300,
                      size: 96.0,
                    ),
                    Text(
                      'Nothing found',
                      style: Work4MeTextStyle.subHeadLine,
                    ),
                    const Text(
                      'We found no near by vendor for this service. '
                      'Please check back later.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final ptrId = 'vendors-screen-$id';
          final isRefreshing = stateAsyncValue.isRefreshing;
          final isPullToRefresh = ref.watch(didPullToRefreshProvider(ptrId));
          final showBottomLoadingSpinner = isRefreshing && !isPullToRefresh;

          return RefreshIndicator(
            notificationPredicate: notifier.onNotification,
            onRefresh: () => notifier.onPullToRefresh(ptrId),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.all(8.0.sp),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0.r),
                        color: epicBlue.withOpacity(.08),
                      ),
                      child: Text(
                        Work4MeText.vendorListSubtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: epicBlue),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16.0.h)),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      childCount:
                          data.length + (showBottomLoadingSpinner ? 1 : 0),
                      (context, index) {
                        if (index == data.length && showBottomLoadingSpinner) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0.h),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 3.0.w,
                                strokeCap: StrokeCap.round,
                                backgroundColor: epicBlueSecondary,
                                color: epicBlue,
                              ),
                            ),
                          );
                        }

                        final vendorService = data.elementAt(index);

                        return Padding(
                          padding: EdgeInsets.only(
                            top: index == 0 ? 0 : 12.0.h,
                          ),
                          child: VendorServiceCard(
                            vendorService: vendorService,
                            onPressed: () => notifier.onVendorService(
                              context,
                              vendorService,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 32.0.h)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
