import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/models/service.dart';
import '../../data/models/vendor_service.dart';
import '../../utils/paginated_provider.dart';
import 'components/cards.dart';
import 'provider.dart';

class VendorsPage extends ConsumerWidget {
  const VendorsPage({super.key});

  static const String routeName = 'vendor-list';

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final Service service =
        ModalRoute.of(context)!.settings.arguments as Service;
    final int id = service.id;

    final AsyncValue<List<VendorService>> stateAsyncValue =
        ref.watch(vendorsFutureNotifierProvider(id));
    final notifier =
        ref.read(vendorsFutureNotifierProvider(id).notifier);

    return Scaffold(
      appBar: AppBar(title: Text('${service.name} service')),
      body: stateAsyncValue.when(
        loading: () {
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0.w),
              child: Column(
                spacing: 8.0.h,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox.square(
                        dimension: 88.0.w,
                        child: Semantics(
                          label: 'Loading nearby ${service.name} vendors',
                          child: CircularProgressIndicator(
                            strokeWidth: 6.0.w,
                            backgroundColor: tileColor.withValues(alpha: .8),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(12.0.w),
                        decoration: ShapeDecoration(
                          shape: const CircleBorder(),
                          color: tileColor.withValues(alpha: .5),
                        ),
                        child: Icon(
                          size: 48.0.spMin,
                          Icons.pin_drop_rounded,
                          color: Colors.orange.shade600,
                        ),
                      ),
                    ],
                  ),
                  2.0.verticalSpace,
                  Text(
                    'Looking for ${service.name} vendors',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.0.spMin,
                    ),
                  ),
                  Text(
                    'We’re searching for ${service.name} vendors near you...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.0.spMin,
                      fontWeight: FontWeight.w300,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  88.0.verticalSpace,
                ],
              ),
            ),
          );
        },
        error: (final Object error, final StackTrace stackTrace) {
          return NetworkErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => notifier.onRefresh(true),
          );
        },
        data: (final List<VendorService> data) {
          if (data.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16.0.sp),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    SizedBox(height: 8.0.h),
                    const Text(
                      'We found no nearby vendor for this service.\nPull to refresh or try again later.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.0.h),
                    TextButton(
                      onPressed: () => notifier.onRefresh(true),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final String ptrId = 'vendors-screen-$id';
          final bool isRefreshing = stateAsyncValue.isRefreshing;
          final bool isPullToRefresh = ref.watch(didPullToRefreshProvider(ptrId));
          final bool showBottomLoadingSpinner = isRefreshing && !isPullToRefresh;

          return RefreshIndicator(
            notificationPredicate: notifier.onNotification,
            onRefresh: () => notifier.onPullToRefresh(ptrId),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16.0.w,
                vertical: 8.0.h,
              ),
              child: CustomScrollView(
                // Always allow pull‑to‑refresh, even with short lists
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Text(
                      // show count
                      '${service.name} vendors near you (${data.length})',
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16.0.h)),

                  // Main list (stable keys)
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: 30.0.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (final BuildContext context, final int index) {
                          final VendorService vendorService = data[index];

                          return Padding(
                            key: ValueKey<String>(vendorService.id),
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
                        childCount: data.length,
                      ),
                    ),
                  ),

                  // Bottom spinner sliver (avoids index shifting)
                  if (showBottomLoadingSpinner)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.0.h),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 3.0.w,
                            strokeCap: StrokeCap.round,
                            backgroundColor: epicBlueSecondary,
                            color: epicBlue,
                          ),
                        ),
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
